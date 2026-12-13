package com.lemarc.pianochord

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.pm.PackageManager
import android.media.midi.MidiDevice
import android.media.midi.MidiDeviceInfo
import android.media.midi.MidiManager
import android.media.midi.MidiOutputPort
import android.media.midi.MidiReceiver
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * MIDI keyboards over USB and Bluetooth LE (android.media.midi).
 *
 * Methods on "pianochord/midi": available, list, connect {id}, disconnect, scanBluetooth.
 * Events on "pianochord/midi/events": {event: note, note, velocity, on}, {event: devices},
 * {event: disconnected}, {event: scanDone}.
 *
 * Device ids: "dev:<MidiDeviceInfo id>" for devices Android already knows (USB, opened
 * Bluetooth), "ble:<address>" for Bluetooth keyboards found by a scan.
 */
@SuppressLint("MissingPermission")
@Suppress("DEPRECATION")
class MidiChannel(
    private val activity: MainActivity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private val manager: MidiManager? =
        if (activity.packageManager.hasSystemFeature(PackageManager.FEATURE_MIDI)) {
            activity.getSystemService(Context.MIDI_SERVICE) as? MidiManager
        } else {
            null
        }
    private var sink: EventChannel.EventSink? = null
    private var device: MidiDevice? = null
    private var port: MidiOutputPort? = null
    private var connectedId: String? = null
    private val found = linkedMapOf<String, BluetoothDevice>()
    private val foundNames = mutableMapOf<String, String>()
    private var scanCallback: ScanCallback? = null
    private val parser = MidiParser { status, data1, data2 ->
        val command = status and 0xF0
        when {
            command == 0x90 && data2 > 0 -> emitNote(data1, data2, true)
            command == 0x80 || command == 0x90 -> emitNote(data1, 0, false)
        }
    }
    private val receiver = object : MidiReceiver() {
        override fun onSend(msg: ByteArray, offset: Int, count: Int, timestamp: Long) {
            parser.feed(msg, offset, count)
        }
    }
    private val deviceCallback = object : MidiManager.DeviceCallback() {
        override fun onDeviceAdded(info: MidiDeviceInfo) {
            emit(mapOf("event" to "devices"))
        }

        override fun onDeviceRemoved(info: MidiDeviceInfo) {
            if (idOf(info) == connectedId) {
                closeDevice()
                emit(mapOf("event" to "disconnected"))
            }
            emit(mapOf("event" to "devices"))
        }
    }

    init {
        MethodChannel(messenger, "pianochord/midi").setMethodCallHandler(this)
        EventChannel(messenger, "pianochord/midi/events").setStreamHandler(this)
        manager?.registerDeviceCallback(deviceCallback, main)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "available" -> result.success(manager != null)
            "list" -> result.success(list())
            "connect" -> connect(call.argument<String>("id") ?: "", result)
            "disconnect" -> {
                closeDevice()
                emit(mapOf("event" to "devices"))
                result.success(null)
            }
            "scanBluetooth" -> scanBluetooth(result)
            else -> result.notImplemented()
        }
    }

    private fun idOf(info: MidiDeviceInfo) = "dev:${info.id}"

    private fun nameOf(info: MidiDeviceInfo): String {
        val p = info.properties
        return p.getString(MidiDeviceInfo.PROPERTY_NAME)
            ?: p.getString(MidiDeviceInfo.PROPERTY_PRODUCT)
            ?: "MIDI"
    }

    private fun known(): List<MidiDeviceInfo> =
        (manager?.devices ?: emptyArray()).filter { it.outputPortCount > 0 }

    private fun list(): List<Map<String, Any?>> {
        val result = mutableListOf<Map<String, Any?>>()
        val knownBluetooth = mutableSetOf<String>()
        for (info in known()) {
            val type = when (info.type) {
                MidiDeviceInfo.TYPE_USB -> "usb"
                MidiDeviceInfo.TYPE_BLUETOOTH -> "bluetooth"
                else -> "other"
            }
            if (info.type == MidiDeviceInfo.TYPE_BLUETOOTH) {
                val bt = info.properties.getParcelable<BluetoothDevice>(
                    MidiDeviceInfo.PROPERTY_BLUETOOTH_DEVICE,
                )
                bt?.address?.let { knownBluetooth.add(it) }
            }
            result.add(
                mapOf(
                    "id" to idOf(info),
                    "name" to nameOf(info),
                    "type" to type,
                    "connected" to (idOf(info) == connectedId),
                ),
            )
        }
        for ((address, _) in found) {
            if (address in knownBluetooth) continue
            result.add(
                mapOf(
                    "id" to "ble:$address",
                    "name" to (foundNames[address] ?: address),
                    "type" to "bluetooth",
                    "connected" to false,
                ),
            )
        }
        return result
    }

    private fun connect(id: String, result: MethodChannel.Result) {
        val midi = manager ?: return result.error("UNAVAILABLE", "No MIDI support", null)
        if (id.startsWith("dev:")) {
            val info = known().firstOrNull { idOf(it) == id }
                ?: return result.error("NOT_FOUND", "Device not found", null)
            midi.openDevice(info, { opened -> onOpened(opened, result) }, main)
        } else if (id.startsWith("ble:")) {
            val address = id.removePrefix("ble:")
            val bt = found[address] ?: return result.error("NOT_FOUND", "Device not found", null)
            activity.withPermissions(bluetoothPermissions()) { granted ->
                if (!granted) {
                    result.error("PERMISSION_DENIED", "Bluetooth permission denied", null)
                } else {
                    stopScan()
                    midi.openBluetoothDevice(bt, { opened -> onOpened(opened, result) }, main)
                }
            }
        } else {
            result.error("NOT_FOUND", "Unknown device id", null)
        }
    }

    private fun onOpened(opened: MidiDevice?, result: MethodChannel.Result) {
        if (opened == null) {
            result.error("OPEN_FAILED", "Could not open the MIDI device", null)
            return
        }
        closeDevice()
        val portNumber = opened.info.ports
            .firstOrNull { it.type == MidiDeviceInfo.PortInfo.TYPE_OUTPUT }?.portNumber ?: 0
        val out = opened.openOutputPort(portNumber)
        if (out == null) {
            opened.close()
            result.error("OPEN_FAILED", "Could not open the MIDI output port", null)
            return
        }
        out.connect(receiver)
        device = opened
        port = out
        connectedId = idOf(opened.info)
        emit(mapOf("event" to "devices"))
        result.success(null)
    }

    private fun closeDevice() {
        try {
            port?.disconnect(receiver)
            port?.close()
        } catch (_: Exception) {
        }
        try {
            device?.close()
        } catch (_: Exception) {
        }
        port = null
        device = null
        connectedId = null
    }

    private fun bluetoothPermissions(): Array<String> =
        if (Build.VERSION.SDK_INT >= 31) {
            arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun scanBluetooth(result: MethodChannel.Result) {
        if (manager == null) return result.error("UNAVAILABLE", "No MIDI support", null)
        activity.withPermissions(bluetoothPermissions()) { granted ->
            if (!granted) {
                result.error("PERMISSION_DENIED", "Bluetooth permission denied", null)
                return@withPermissions
            }
            val adapter = (activity.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter
            if (adapter == null || !adapter.isEnabled) {
                result.error("BLUETOOTH_OFF", "Bluetooth is off", null)
                return@withPermissions
            }
            val scanner = adapter.bluetoothLeScanner
                ?: return@withPermissions result.error("BLUETOOTH_OFF", "Bluetooth is off", null)
            stopScan()
            val callback = object : ScanCallback() {
                override fun onScanResult(callbackType: Int, scan: ScanResult) {
                    val address = scan.device.address
                    if (!found.containsKey(address)) {
                        found[address] = scan.device
                        scan.scanRecord?.deviceName?.let { foundNames[address] = it }
                        emit(mapOf("event" to "devices"))
                    }
                }

                override fun onScanFailed(errorCode: Int) {
                    scanCallback = null
                    emit(mapOf("event" to "scanDone"))
                }
            }
            val filter = ScanFilter.Builder()
                .setServiceUuid(ParcelUuid.fromString(MIDI_SERVICE_UUID))
                .build()
            val settings = ScanSettings.Builder()
                .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
                .build()
            scanner.startScan(listOf(filter), settings, callback)
            scanCallback = callback
            main.postDelayed({
                if (scanCallback === callback) {
                    stopScan()
                    emit(mapOf("event" to "scanDone"))
                }
            }, SCAN_MILLIS)
            result.success(null)
        }
    }

    private fun stopScan() {
        val callback = scanCallback ?: return
        scanCallback = null
        try {
            (activity.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)
                ?.adapter?.bluetoothLeScanner?.stopScan(callback)
        } catch (_: Exception) {
        }
    }

    private fun emitNote(note: Int, velocity: Int, on: Boolean) {
        emit(mapOf("event" to "note", "note" to note, "velocity" to velocity, "on" to on))
    }

    private fun emit(event: Map<String, Any?>) {
        main.post { sink?.success(event) }
    }

    fun dispose() {
        stopScan()
        closeDevice()
        manager?.unregisterDeviceCallback(deviceCallback)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    companion object {
        const val MIDI_SERVICE_UUID = "03B80E5A-EDE8-4B33-A751-6CE34EC4C700"
        const val SCAN_MILLIS = 15000L
    }
}

/** Splits a MIDI byte stream into channel messages (running status, SysEx skipped). */
class MidiParser(private val onMessage: (Int, Int, Int) -> Unit) {
    private var status = 0
    private val data = IntArray(2)
    private var count = 0
    private var inSysEx = false

    fun feed(bytes: ByteArray, offset: Int, length: Int) {
        for (i in offset until offset + length) {
            val b = bytes[i].toInt() and 0xFF
            when {
                b >= 0xF8 -> Unit // Real-time: does not affect running status.
                b == 0xF0 -> {
                    inSysEx = true
                    status = 0
                }
                b == 0xF7 -> {
                    inSysEx = false
                    status = 0
                }
                b >= 0x80 -> {
                    inSysEx = false
                    status = if (b < 0xF0) b else 0
                    count = 0
                }
                inSysEx || status == 0 -> Unit
                else -> {
                    data[count++] = b
                    val needed = when (status and 0xF0) {
                        0xC0, 0xD0 -> 1
                        else -> 2
                    }
                    if (count >= needed) {
                        onMessage(status, data[0], if (needed == 2) data[1] else 0)
                        count = 0
                    }
                }
            }
        }
    }
}
