package com.lemarc.pianochord

import android.Manifest
import android.annotation.SuppressLint
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import android.os.Process
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Microphone audio for the chord recognizer: 44.1 kHz mono 16-bit PCM, sent to Dart in
 * chunks of 2048 samples (little-endian bytes) on "pianochord/mic/samples".
 *
 * The VOICE_RECOGNITION source is used first: Android requires it to have no automatic
 * gain and no noise suppression, which would otherwise distort the piano sound.
 */
class MicrophoneChannel(
    private val activity: MainActivity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var record: AudioRecord? = null
    private var thread: Thread? = null

    @Volatile
    private var running = false

    init {
        MethodChannel(messenger, "pianochord/mic").setMethodCallHandler(this)
        EventChannel(messenger, "pianochord/mic/samples").setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> activity.withPermissions(arrayOf(Manifest.permission.RECORD_AUDIO)) { granted ->
                if (!granted) {
                    result.error("PERMISSION_DENIED", "Microphone permission denied", null)
                } else {
                    try {
                        result.success(start())
                    } catch (e: Exception) {
                        result.error("MIC_ERROR", e.message, null)
                    }
                }
            }
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    @SuppressLint("MissingPermission")
    private fun start(): Int {
        if (running) return SAMPLE_RATE
        val minBuffer = AudioRecord.getMinBufferSize(
            SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT,
        )
        val bufferBytes = maxOf(minBuffer, CHUNK * 2 * 4)
        val rec = open(bufferBytes)
        rec.startRecording()
        record = rec
        running = true
        thread = Thread {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_AUDIO)
            val samples = ShortArray(CHUNK)
            while (running) {
                val n = rec.read(samples, 0, CHUNK)
                if (n < 0) {
                    main.post { sink?.error("MIC_ERROR", "AudioRecord.read failed: $n", null) }
                    break
                }
                if (n == 0) continue
                val bytes = ByteArray(n * 2)
                for (i in 0 until n) {
                    val v = samples[i].toInt()
                    bytes[2 * i] = (v and 0xFF).toByte()
                    bytes[2 * i + 1] = ((v shr 8) and 0xFF).toByte()
                }
                main.post { sink?.success(bytes) }
            }
        }.also { it.start() }
        return SAMPLE_RATE
    }

    @SuppressLint("MissingPermission")
    private fun open(bufferBytes: Int): AudioRecord {
        val sources = intArrayOf(
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            MediaRecorder.AudioSource.MIC,
        )
        for (source in sources) {
            try {
                val rec = AudioRecord(
                    source, SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT, bufferBytes,
                )
                if (rec.state == AudioRecord.STATE_INITIALIZED) return rec
                rec.release()
            } catch (_: Exception) {
                // Try the next source.
            }
        }
        throw IllegalStateException("No microphone available")
    }

    fun stop() {
        running = false
        thread?.join(500)
        thread = null
        record?.let {
            try {
                it.stop()
            } catch (_: Exception) {
            }
            it.release()
        }
        record = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    companion object {
        const val SAMPLE_RATE = 44100
        const val CHUNK = 2048
    }
}
