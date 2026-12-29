// Test helper for macOS. Not part of Vamplifier.
//
//   mac-audio use NAME       make NAME the default output, at full volume
//   mac-audio id NAME        show the ID that macOS keeps for NAME
//   mac-audio rate [HZ]      show or set the output's sample rate
//   mac-audio record OUT     save what the output plays, as 24-bit, until stopped.
//                            Needs a loopback device such as BlackHole.
//
// `rate` and `record` are about the default output, or the one named in $OUTPUT.
// Recording never changes the sample rate, so it can't hide a player that doesn't.
#include <CoreAudio/CoreAudio.h>
#include <math.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define GLOBAL kAudioObjectPropertyScopeGlobal
#define CHECK(call, what) \
  do { OSStatus s = (call); if (s) { fprintf(stderr, "%s failed: %d\n", what, (int)s); exit(1); } } while (0)

static AudioObjectPropertyAddress at(UInt32 selector, UInt32 scope, UInt32 element) {
  return (AudioObjectPropertyAddress){selector, scope, element};
}

static void get_text(AudioDeviceID d, UInt32 selector, char *text, size_t room) {
  CFStringRef s = NULL;
  UInt32 n = sizeof s;
  AudioObjectPropertyAddress a = at(selector, GLOBAL, 0);
  snprintf(text, room, "?");
  if (AudioObjectGetPropertyData(d, &a, 0, NULL, &n, &s) || !s) return;
  CFStringGetCString(s, text, (CFIndex)room, kCFStringEncodingUTF8);
  CFRelease(s);
}

// The output called NAME. Without one, the program ends.
static AudioDeviceID named(const char *name) {
  AudioDeviceID all[64];
  UInt32 n = sizeof all;
  AudioObjectPropertyAddress a = at(kAudioHardwarePropertyDevices, GLOBAL, 0);
  CHECK(AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, NULL, &n, all), "listing devices");
  AudioDeviceID found = 0;
  for (UInt32 i = 0; i < n / sizeof *all; i++) {
    char text[256];
    get_text(all[i], kAudioObjectPropertyName, text, sizeof text);
    fprintf(stderr, "device: %s\n", text);
    if (!strcmp(text, name)) found = all[i];
  }
  if (!found) { fprintf(stderr, "no device called %s\n", name); exit(1); }
  return found;
}

static AudioDeviceID output(void) {
  const char *name = getenv("OUTPUT");
  if (name) return named(name);
  AudioDeviceID d = 0;
  UInt32 n = sizeof d;
  AudioObjectPropertyAddress a = at(kAudioHardwarePropertyDefaultOutputDevice, GLOBAL, 0);
  CHECK(AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, NULL, &n, &d), "finding the output");
  return d;
}

static double get_rate(AudioDeviceID d) {
  Float64 r = 0;
  UInt32 n = sizeof r;
  AudioObjectPropertyAddress a = at(kAudioDevicePropertyNominalSampleRate, GLOBAL, 0);
  CHECK(AudioObjectGetPropertyData(d, &a, 0, NULL, &n, &r), "reading the rate");
  return r;
}

static int use(const char *name) {
  AudioDeviceID found = named(name);
  AudioObjectPropertyAddress a = at(kAudioHardwarePropertyDefaultOutputDevice, GLOBAL, 0);
  CHECK(AudioObjectSetPropertyData(kAudioObjectSystemObject, &a, 0, NULL, sizeof found, &found), "choosing the output");
  for (UInt32 e = 0; e <= 2; e++) {
    Float32 v = 1;
    a = at(kAudioDevicePropertyVolumeScalar, kAudioObjectPropertyScopeOutput, e);
    if (!AudioObjectHasProperty(found, &a)) continue;
    AudioObjectSetPropertyData(found, &a, 0, NULL, sizeof v, &v);
    UInt32 vn = sizeof v;
    AudioObjectGetPropertyData(found, &a, 0, NULL, &vn, &v);
    printf("volume %u: %.3f\n", (unsigned)e, v);
  }
  return output() == found ? 0 : 1;
}

static int id(const char *name) {
  char text[256];
  get_text(named(name), kAudioDevicePropertyDeviceUID, text, sizeof text);
  puts(text);
  return 0;
}

static int rate(const char *hz) {
  AudioDeviceID d = output();
  if (hz) {
    Float64 want = atof(hz);
    AudioObjectPropertyAddress a = at(kAudioDevicePropertyNominalSampleRate, GLOBAL, 0);
    CHECK(AudioObjectSetPropertyData(d, &a, 0, NULL, sizeof want, &want), "setting the rate");
    for (int i = 0; i < 100 && get_rate(d) != want; i++) usleep(20000);
  }
  printf("output is at %.0f Hz\n", get_rate(d));
  return 0;
}

// One minute of stereo at 192 kHz.
#define ROOM (192000u * 2 * 60)
static float *heard;
static _Atomic size_t count;
static size_t clocks, skips;
static double expected, missed;
// Where the device's clock was at the sample heard[base].
static size_t base;
static double base_time;
static volatile sig_atomic_t stopped;

static void on_signal(int s) { (void)s; stopped = 1; }

static OSStatus tap(AudioObjectID d, const AudioTimeStamp *now, const AudioBufferList *in,
                    const AudioTimeStamp *in_time, AudioBufferList *out, const AudioTimeStamp *out_time, void *user) {
  (void)d; (void)now; (void)out; (void)out_time; (void)user;
  if (!in || in->mNumberBuffers < 1 || !in->mBuffers[0].mData) return 0;
  size_t channels = in->mBuffers[0].mNumberChannels, n = in->mBuffers[0].mDataByteSize / sizeof(float);
  size_t have = atomic_load(&count);
  double time = in_time->mSampleTime, jump = time - expected;
  if (!clocks || jump < 0 || jump > 48000) {
    // A new clock, because the sample rate changed.
    clocks++;
    base = have;
    base_time = time;
  } else if (jump > 0) {
    // macOS skipped this recorder's turn. Leave a hole, so that the rest stays in its place.
    skips++;
    missed += jump;
  }
  expected = time + n / channels;
  size_t to = base + (size_t)llrint(time - base_time) * channels;
  if (to >= ROOM) { atomic_store(&count, ROOM); return 0; }
  if (n > ROOM - to) n = ROOM - to;
  memcpy(heard + to, in->mBuffers[0].mData, n * sizeof(float));
  atomic_store(&count, to + n);
  return 0;
}

static int record(const char *path) {
  heard = malloc(ROOM * sizeof(float));
  if (!heard) return 1;
  memset(heard, 0, ROOM * sizeof(float)); // so recording never waits for memory
  signal(SIGINT, on_signal);
  signal(SIGTERM, on_signal);
  AudioDeviceID d = output();
  AudioDeviceIOProcID id = NULL;
  CHECK(AudioDeviceCreateIOProcID(d, tap, NULL, &id), "opening the recorder");
  CHECK(AudioDeviceStart(d, id), "starting the recorder");
  while (!stopped && atomic_load(&count) < ROOM) usleep(50000);
  AudioDeviceStop(d, id);
  AudioDeviceDestroyIOProcID(d, id);

  FILE *f = fopen(path, "wb");
  if (!f) { perror(path); return 1; }
  size_t total = atomic_load(&count), uneven = 0, loud = 0;
  for (size_t i = 0; i < total; i++) {
    double x = heard[i] * 8388608.0, r = rint(x);
    if (x != r) uneven++;
    if (r != 0) loud++;
    if (r > 8388607) r = 8388607;
    if (r < -8388608) r = -8388608;
    int v = (int)r;
    unsigned char b[3] = {v & 255, (v >> 8) & 255, (v >> 16) & 255};
    fwrite(b, 1, 3, f);
  }
  fclose(f);
  printf("recorded %zu samples: %zu not silent, %zu that aren't exact 24-bit values\n", total, loud, uneven);
  printf("the output had %zu clocks, and macOS skipped %zu turns of the recorder (%.0f samples)\n", clocks, skips, missed);
  return 0;
}

int main(int argc, char **argv) {
  if (argc >= 3 && !strcmp(argv[1], "use")) return use(argv[2]);
  if (argc >= 3 && !strcmp(argv[1], "id")) return id(argv[2]);
  if (argc >= 2 && !strcmp(argv[1], "rate")) return rate(argc > 2 ? argv[2] : NULL);
  if (argc >= 3 && !strcmp(argv[1], "record")) return record(argv[2]);
  fprintf(stderr, "usage: mac-audio use NAME | id NAME | rate [HZ] | record OUT\n");
  return 2;
}
