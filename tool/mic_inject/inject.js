// Streams mono 16-bit WAV files into a running emulator's virtual microphone, through
// the emulator's gRPC API (EmulatorController/injectAudio). See README.md, "Testing the
// microphone on an emulator".
//
//   node tool/mic_inject/inject.js <file.wav> [<file.wav> ...]
//
// The emulator must be started with `-grpc 8554 -grpc-use-token`, and the app must be
// recording (Microphone screen or a lesson open): the emulator only takes audio while
// the guest reads the microphone. Files are separated by 1 s of silence.
const fs = require('fs');
const os = require('os');
const path = require('path');
const grpc = require('@grpc/grpc-js');
const loader = require('@grpc/proto-loader');

const sdk = process.env.ANDROID_SDK_ROOT || process.env.ANDROID_HOME
  || path.join(process.env.LOCALAPPDATA || '', 'Android', 'Sdk');
const protoDir = path.join(sdk, 'emulator', 'lib');

/// Port and token of the newest running emulator started with -grpc-use-token.
function emulator() {
  const dir = path.join(os.tmpdir(), 'avd', 'running');
  const inis = fs.existsSync(dir)
    ? fs.readdirSync(dir).filter((f) => /^pid_\d+\.ini$/.test(f))
      .map((f) => path.join(dir, f))
      .sort((a, b) => fs.statSync(b).mtimeMs - fs.statSync(a).mtimeMs)
      .map((f) => fs.readFileSync(f, 'utf8'))
      .filter((t) => /^grpc\.token=/m.test(t))
    : [];
  if (!inis.length) {
    throw new Error('No running emulator with a gRPC token: start it with -grpc 8554 -grpc-use-token');
  }
  const get = (k) => inis[0].match(new RegExp(`^${k}=(.*)$`, 'm'))[1].trim();
  return { port: get('grpc.port'), token: get('grpc.token') };
}

function readWav(file) {
  const b = fs.readFileSync(file);
  let o = 12;
  let rate = 0;
  let data = null;
  while (o + 8 <= b.length) {
    const id = b.toString('ascii', o, o + 4);
    const size = b.readUInt32LE(o + 4);
    if (id === 'fmt ') {
      if (b.readUInt16LE(o + 8) !== 1 || b.readUInt16LE(o + 10) !== 1 || b.readUInt16LE(o + 22) !== 16) {
        throw new Error(`${file}: need a mono 16-bit PCM WAV`);
      }
      rate = b.readUInt32LE(o + 12);
    } else if (id === 'data') {
      data = b.subarray(o + 8, o + 8 + size);
    }
    o += 8 + size + (size & 1);
  }
  if (!rate || !data) throw new Error(`${file}: not a WAV file`);
  if (rate > 48000) throw new Error(`${file}: the emulator takes at most 48 kHz`);
  return { rate, data };
}

async function main() {
  const files = process.argv.slice(2);
  if (!files.length) {
    console.error('usage: node tool/mic_inject/inject.js <file.wav> [<file.wav> ...]');
    process.exit(64);
  }
  const wavs = files.map(readWav);
  const { rate } = wavs[0];
  if (wavs.some((w) => w.rate !== rate)) throw new Error('all files must have the same sample rate');
  const pcm = Buffer.concat(wavs.flatMap((w) => [w.data, Buffer.alloc(rate * 2)]));

  const def = loader.loadSync(path.join(protoDir, 'emulator_controller.proto'), {
    includeDirs: [protoDir], longs: Number, enums: String, defaults: true,
  });
  const { EmulatorController } = grpc.loadPackageDefinition(def).android.emulation.control;
  const { port, token } = emulator();
  // Insecure channels drop call credentials, so the token goes in each call's metadata.
  const client = new EmulatorController(`localhost:${port}`, grpc.credentials.createInsecure());
  const meta = new grpc.Metadata();
  meta.add('authorization', `Bearer ${token}`);
  const unary = (method, request) => new Promise((resolve, reject) => {
    client[method](request, meta, { deadline: Date.now() + 5000 }, (e, r) => (e ? reject(e) : resolve(r)));
  });

  // Only one microphone can be active: the host's must be off while injecting.
  const { realAudioEnabled } = await unary('getMicrophoneState', {});
  if (realAudioEnabled) await unary('setMicrophoneState', { realAudioEnabled: false });
  try {
    await new Promise((resolve, reject) => {
      const call = client.injectAudio(meta, (e) => (e ? reject(e) : resolve()));
      const format = { samplingRate: rate, channels: 'Mono', format: 'AUD_FMT_S16', mode: 'MODE_UNSPECIFIED' };
      const chunk = Math.floor(rate / 20) * 2; // 50 ms packets (the emulator buffers ~300 ms)
      let i = 0;
      (function pump() {
        while (i < pcm.length) {
          const audio = pcm.subarray(i, i + chunk);
          i += chunk;
          // Blocks (backpressure) while the guest is not reading the microphone.
          if (!call.write({ format, timestamp: Date.now() * 1000, audio })) {
            call.once('drain', pump);
            return;
          }
        }
        call.end();
      })();
    });
    console.log(`injected ${(pcm.length / 2 / rate).toFixed(1)} s at ${rate} Hz`);
  } finally {
    if (realAudioEnabled) await unary('setMicrophoneState', { realAudioEnabled: true });
    client.close();
  }
}

main().catch((e) => {
  console.error(e.details ? `gRPC error ${e.code}: ${e.details}` : e.message);
  process.exit(1);
});
