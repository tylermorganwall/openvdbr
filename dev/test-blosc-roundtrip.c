#include "blosc.h"
#include "fastcopy.h"
#include "shuffle.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>

int openvdbr_logf(const char* format, ...) { (void)format; return 0; }

int main(void) {
  const int n = 32768;
  unsigned char source[32768 + 4], encoded[32768 + BLOSC_MAX_OVERHEAD + 4], restored[32768 + 4];
  unsigned char tmp[32768 + 4];
  unsigned char *src = source + 1, *enc = encoded + 2, *out = restored + 3, *scratch = tmp + 1;
  for (int i = 0; i < n; i++) src[i] = (unsigned char)((i / 31) % 68 ^ (i % 13));
  for (int len = 0; len < 128; len++) {
    assert(fastcopy(out, src, len) == out + len);
    assert(memcmp(out, src, len) == 0);
  }
  for (int dist = 1; dist <= 50; dist++) {
    memcpy(out, src, dist);
    assert(copy_match(out + dist, out, 256) == out + dist + 256);
    for (int i = 0; i < dist + 256; i++) assert(out[i] == src[i % dist]);
  }
  blosc_internal_shuffle(4, n, src, enc);
  blosc_internal_unshuffle(4, n, enc, out);
  assert(memcmp(src, out, n) == 0);
  assert(blosc_internal_bitshuffle(4, n, src, enc, scratch) == n);
  assert(blosc_internal_bitunshuffle(4, n, enc, out, scratch) == n);
  assert(memcmp(src, out, n) == 0);
  const char *const codecs[] = {"blosclz", "lz4", "lz4hc", "zlib", "zstd"};
  for (int i = 0; i < 5; i++) {
    for (int shuffle = 0; shuffle <= 2; shuffle++) {
      for (int width = 1; width <= 8; width *= 2) {
        const int bytes = blosc_compress_ctx(6, shuffle, width, n, src, enc, n + BLOSC_MAX_OVERHEAD, codecs[i], 0, 1);
        assert(bytes > 0);
        assert(blosc_decompress_ctx(enc, out, n, 1) == n);
        assert(memcmp(src, out, n) == 0);
      }
    }
  }
  puts("60 codec round trips, byte/bit shuffle, 128 copy lengths, 50 overlapping distances passed");
  return 0;
}
