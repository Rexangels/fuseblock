// Crystal Nova CPU renderer. Stream RGB24 frames to the encoder in render.py.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#endif
using namespace std;
using std::abs;
using F = float;
struct V {
  F x = 0, y = 0, z = 0;
  V operator+(V b) const { return {x + b.x, y + b.y, z + b.z}; }
  V operator-(V b) const { return {x - b.x, y - b.y, z - b.z}; }
  V operator*(F a) const { return {x * a, y * a, z * a}; }
  V operator*(V b) const { return {x * b.x, y * b.y, z * b.z}; }
  V X(F a) const {
    return {x, y * cos(a) - z * sin(a), z * cos(a) + y * sin(a)};
  }
  V Y(F a) const {
    return {x * cos(a) + z * sin(a), y, z * cos(a) - x * sin(a)};
  }
  V Z(F a) const {
    return {x * cos(a) - y * sin(a), x * sin(a) + y * cos(a), z};
  }
};
F dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
F sat(F x) { return clamp(x, 0.f, 1.f); }
F sm(F x) {
  x = sat(x);
  return x * x * (3 - 2 * x);
}
F sq(F x) { return x * x; }
F rnd() { return F(rand()) / RAND_MAX; }
const int W = 1080, H = 1920, N = W * H;
V im[N], white{1, 1, 1}, gold{1, .235, .002}, blue{.002, .055, 1},
    cyan{.003, .5, 1}, pink{1, .004, .22}, violet{.27, .004, 1};
F depth[N], t, zoom, tilt, roll, off;
unsigned char tex[640 * 640 * 3];
F sec, macro;
unsigned char out[N * 3], mask[N];
V proj(V p) {
  F f = zoom / (14 - p.z);
  return {W/2 + f * p.x, H/2 - f * p.y, 14 - p.z};
}
V world(V p) { return p.X(tilt).Z(roll) + V{0, off, 0}; }
void spark(V p, F r, V c, F streak = 0) {
  p.x *= 1.5f; p.y *= 1.5f; r *= 1.5f; streak *= 1.5f;
  int x = p.x, y = p.y;
  if (x < 0 || x >= W || y < 0 || y >= H || p.z < 1)
    return;
  int b = ceil(r + streak);
  for (int j = max(0, y - b); j <= min(H - 1, y + b); j++)
    for (int i = max(0, x - b); i <= min(W - 1, x + b); i++) {
      int k = j * W + i;
      if (depth[k] < p.z)
        continue;
      F u = abs(i - p.x), v = abs(j - p.y);
      F a = sat(1 - (u * u + v * v) / (r * r));
      if (streak > 0)
        a += sat(1 - (u + v) / streak) * sat(1 - min(u, v) * .85f);
      im[k] = im[k] + c * a;
    }
}
F frac(F x) { return x - floor(x); }
void gem(V P, V ang, F s, V col, F neon, F heat, int seed, bool shard = false) {
  V pc = proj(P);
  if (pc.z < 2)
    return;
  int b = zoom * s * 1.2 / (pc.z - s);
  auto inv = [&](V x) { return x.Z(-ang.z).Y(-ang.y).X(-ang.x); };
  V O = inv(V{0, 0, 14} - P) * (1 / s);
  V L = inv(V{sin(t * 2 + seed * .21f) * .78f, .65, .64});
  V dx = inv({1 / zoom, 0, 0}) * (1 / s), dy = inv({0, -1 / zoom, 0}) * (1 / s),
    dz = inv({0, 0, -1}) * (1 / s);
  F h = shard ? .22 : .49;
  for (int j = max(0, int(pc.y) - b); j <= min(H - 1, int(pc.y) + b); j++) {
    V D = dz + dy * (j - H/2);
    for (int i = max(0, int(pc.x) - b); i <= min(W - 1, int(pc.x) + b); i++) {
      int k = j * W + i;
      V d = D + dx * (i - W/2);
      F l = 0, r = depth[k];
      V normal;
      auto clip = [&](F a, F b, F w, V n) {
        F m = 1 / b, A = (-w - a) * m, B = (w - a) * m;
        if (A > B) {
          swap(A, B);
          n = n * (-1);
        }
        if (A > l) {
          l = A;
          normal = n * (-1);
        }
        r = min(r, B);
      };
      clip(O.x, d.x, h, {1, 0, 0});
      clip(O.y, d.y, .49, {0, 1, 0});
      clip(O.z, d.z, h, {0, 0, 1});
      if (l >= r)
        continue;
      F w = shard ? .51 : .887;
      for (F a : {-1.f, 1.f}) {
        clip(O.x + a * O.y, d.x + a * d.y, w, {.707f, a * .707f, 0});
        clip(O.z + a * O.y, d.z + a * d.y, w, {0, a * .707f, .707f});
        clip(O.x + a * O.z, d.x + a * d.z, shard ? .28 : w,
             {.707f, 0, a * .707f});
        for (F b : {-1.f, 1.f})
          clip(O.x + a * O.y + b * O.z, d.x + a * d.y + b * d.z,
               shard ? .52 : 1.244, {.577f, a * .577f, b * .577f});
      }
      if (l >= r)
        continue;
      depth[k] = l;
      V p = O + d * l;
      F x = abs(p.x), y = abs(p.y), z = abs(p.z), u = max({x, y, z}),
        v = x + y + z - u - min({x, y, z});
      F bevel = sat((v - .39f) * 12),
        edge = sat(1 - abs(u - .49f) * 115) * sat((v - .376f) * 51);
      F line = sat(1 - abs(u + v - .887f) * 95) * sat(1 - abs(u - .49f) * 75);
      F U = p.x + .47 * p.z, Vv = p.y - .35 * p.z;
      F A = abs(frac(U + .21f * d.x * s + seed * .13f) - .5f),
        B = abs(frac(Vv + .33f * d.y * s) - .5f);
      F q = abs(A - B), f = abs(A + B - .47f);
      F caustic = .003f / (.002f + q * q * 5) + .002f / (.001f + f * f * 3);
      F glint =
          abs(frac((U + Vv * .65f) * .72f - t * .54f + seed * .12f) - .5f);
      F sparkle = sat(1 - glint * 24);
      F fac = (q > .21 ? .15 : .55) + (A > B ? .4 : 0) + (A + B > .52 ? .5 : 0);
      F spec = sat(abs(dot(normal, L)) * .91f + .1f);
      F grain =
          frac(sin(floor(U * 78) * 77.3f + floor(Vv * 78) * 13.7f) * 1324.3f);
      F intensity = (.12f + fac * (.21f + v * v * 2) + caustic * .47f +
                     bevel * .8f + sparkle * .8f + grain * .085f);
      V c = col * (intensity * .63f) +
            white * (.003f + sq(sparkle) * .07f +
                     sq(sq(spec)) * (.029f + bevel * .42f) + line * 1.8f +
                     edge * .44f);
      if (grain > .988f)
        c = c + white * (sparkle * 3 + .16f);
      if (neon > 0) {
        F crack = sat(1 - abs(p.x - p.y * .7f + .032f * sin(p.y * 34) +
                              .013f * sin(p.y * 87) + .26f * sin(seed)) *
                              90);
        V nc = P.x < 0 ? pink : cyan;
        c = c * (1 - neon) + (V{.013, .012, .034} * (1 + grain + fac) +
                              nc * (.025f + bevel * .22f + edge * 1.7f +
                                    crack * .75f + line * 4) +
                              white * (line * .8f + sparkle * .05f)) *
                                 neon;
      }
      if (!shard && neon < 1) {
        F tx = (z >= x ? p.x : p.z), ty = (z >= y ? p.y : p.z);
        if (seed % 2)
          swap(tx, ty);
        F shift =
            .026f * sin((sec > 12 ? sec - 13 : sec) * 2.9f + ty * 3 + seed);
        int ix = clamp(int(320 + 620 * tx + shift * 510), 0, 639),
            iy = clamp(int(320 + 620 * ty +
                           14 * cos((sec > 12 ? sec - 13 : sec) * 2 + tx * 5)),
                       0, 639);
        int k2 = 3 * (iy * 640 + ix);
        F R = tex[k2] / 255.f, G = tex[k2 + 1] / 255.f, B = tex[k2 + 2] / 255.f;
        F light = R * R * .52f + G * G * 1.45f;
        V inner = col * (light * light * 1.32f) + white * (B * B * B * .76f);
        F contrast = .38f + .62f * sat(light);
        c = c * (neon + (1 - neon) * (.27f + bevel * .42f)) +
            inner * ((1 - neon) * (.94f - .64f * bevel) * contrast) +
            white * ((1 - neon) * (line * .89f + sq(sparkle) * light * .32f));
      }
      im[k] = c + col * (heat * 3) + white * (heat * heat * 1.7f);
    }
  }
}
const int B = 4, M = N / 16;
V buf[M], tmp[M], glow[M];
// Multi-scale bloom and tone mapping.
void post() {
  for (int j = 0; j < H / 4; j++)
    for (int i = 0; i < W / 4; i++) {
      int k = j * (W/4) + i;
      V a;
      for (int y = 0; y < 4; y++)
        for (int x = 0; x < 4; x++) {
          V c = im[(4 * j + y) * W + 4 * i + x];
          a = a + c * sat(max({c.x, c.y, c.z}) - .52f);
        }
      buf[k] = a * (1.f / 16);
      glow[k] = {};
    }
  for (int r : {1, 2, 5, 12}) {
    for (int j = 0; j < (H/4); j++)
      for (int i = 0; i < (W/4); i++) {
        V a;
        for (int x = max(0, i - r); x <= min((W/4-1), i + r); x++)
          a = a + buf[j * (W/4) + x];
        tmp[j * (W/4) + i] = a * (1.f / (2 * r + 1));
      }
    for (int j = 0; j < (H/4); j++)
      for (int i = 0; i < (W/4); i++) {
        int k = j * (W/4) + i;
        V a;
        for (int y = max(0, j - r); y <= min((H/4-1), j + r); y++)
          a = a + tmp[y * (W/4) + i];
        buf[k] = a * (1.f / (2 * r + 1));
        glow[k] = glow[k] + buf[k] * .13f;
      }
  }
  auto tone = [](F x) {
    return (unsigned char)(255 * sqrt(sat((x * (2.51f * x + .03f)) /
                                          (x * (2.43f * x + .59f) + .14f))));
  };
  for (int j = 0; j < H; j++)
    for (int i = 0; i < W; i++) {
      int k = j * W + i, m = (j / 4) * (W/4) + i / 4;
      F a = (i % 4) * .25f, b = (j % 4) * .25f;
      V g = glow[m];
      if (i < W-4 && j < H-4)
        g = (g * (1 - a) + glow[m + 1] * a) * (1 - b) +
            (glow[m + (W/4)] * (1 - a) + glow[m + (W/4+1)] * a) * b;
      V c = im[k] + g;
      out[k * 3] = tone(c.x);
      out[k * 3 + 1] = tone(c.y);
      out[k * 3 + 2] = tone(c.z);
    }
  fwrite(out, 1, sizeof out, stdout);
}
int main(int argc, char **argv) {
  if (argc != 5)
    return 2;
#ifdef _WIN32
  _setmode(_fileno(stdout), _O_BINARY);
#endif
  auto load = [](const char *path, unsigned char *dst, size_t size) {
    FILE *f = fopen(path, "rb");
    if (!f)
      return false;
    bool ok = fread(dst, 1, size, f) == size;
    fclose(f);
    return ok;
  };
  if (!load("tex", tex, sizeof tex) || !load("mask", mask, N))
    return 3;
  int first = atoi(argv[1]), last = atoi(argv[2]), seed = atoi(argv[3]);
  bool boardFirst = atoi(argv[4]);
  for (int frame = first; frame < last; frame++) {
    // Retiming maps the 13-second cut to the original Nova simulation clock.
    sec = frame / 30.f;
    t = sec < 2    ? 0
        : sec < 5  ? (sec - 2) * .9f
        : sec < 6  ? 2.7f + (sec - 5) * .9f
        : sec < 7  ? 3.6f + (sec - 6) * 1.42f
        : sec < 10 ? 5.02f + (sec - 7) * .407f
                   : 6.241f + (sec - 10) * .94f;
    macro = 1 - sm((sec - 1.15f) / 1.42f) + sm((sec - 12.12f) / .88f);
    F clock = sec > 12 ? sec - 13 : sec;
    srand(seed);
    if (boardFirst && sec < 3) {
      macro = 0;
      t = 0.1f * sec * sec * sec;  // Match time 0.9 and speed 0.9 at 3 s.
    }
    F drop = sm((t - 3.12f) / .48f), intro = 1 - sm(t / 1.08f),
      end = sm((t - 6.24f) / .56f);
    F shock = exp(-abs(t - 3.6f) * 10), burst = exp(-abs(t - 5.03f) * 8);
    zoom = 1360 + 390 * intro + 180 * sm(t / 3) - 285 * sm((t - 3.6f) * 2) +
           370 * sm((t - 4.5f) * 1.4f) + 130 * shock;
    zoom *= 1.5f;
    tilt =
        -.88f + .32f * sm(t / 3.6f) + .21f * intro - .31f * sm((t - 4) * .8f);
    roll = -.31f * intro + .09f * sin(t * 1.8f) + .026f * sin(80 * t) * shock +
           .48f * sm((t - 4.6f) * .6f);
    off = -1.62f * (1 - drop) + .54f * intro + .12f * shock * sin(79 * t);
    for (int j = 0; j < H; j++)
      for (int i = 0; i < W; i++) {
        int k = j * W + i;
        depth[k] = 100;
        F x = (i - W/2) / (W*.5f), y = (j - H/2) / (H*.5f);
        F neb = sq(sin(x * 3 + y * 5 + t * .36f + .52f * sin(y * 13 + x * 4)));
        im[k] =
            V{.004, .002, .014} +
            (x > 0 ? blue : violet) *
                (.041f * (.36f + neb) * sat(1.4f - y * y) * (.9f - end * .6f)) +
            gold * (shock * .55f + burst * .42f);
      }
    for (int i = 0; i < 1650; i++) {
      F x = rnd() * 720, y = rnd() * 1280, a = rnd();
      spark({x, fmod(y + t * (4 + 24 * a), 1280.f), 40}, .6f + a * 1.1f,
            white * (.04f + sq(sin(t * 2 + i)) * .48f), a > .99 ? 6 : 0);
    }
    for (int i = 0; i < 34; i++) {
      F x = (rnd() > .5 ? 1 : -1) * (2.45f + 2.2f * rnd()), y = rnd() * 16 - 8,
        z = rnd() * 5;
      F size = .17f + rnd() * .65f;
      if (macro < .6f)
        gem({x + .32f * sin(t + i), y + .7f * cos(i + t * .84f), z},
            {t + i, i + .6f * t, t * .32f + i}, size * (1 - .6f * end),
            i % 2 ? cyan : violet, 0, 0, i, true);
    }
    int id = 0;
    for (int j = -3; j <= 3; j++)
      for (int i = -3; i <= 3; i++) {
        id++;
        bool hero = (j == 0 && abs(i) <= 1) || (j == -1 && i == 0);
        F dist = hypot(i, j), wave = t - 3.6f - dist * .14f;
        F h = sm(wave * 6), hit = 5.02f + dist * .17f, age = max(0.f, t - hit);
        V color = hero ? gold
                       : (id % 3 == 0   ? cyan
                          : id % 3 == 1 ? blue
                                        : violet);
        F lift = 3.62f + .12f * sin(t * 5) + .34f * sm((t - 2.6f) * 2);
        F yaw = hero ? (.42f * intro + .14f * sin(t * 2)) * (1 - drop) : 0;
        V pos = world(V{F(i), F(j), 0}.Y(yaw) +
                      V{0, 0, hero ? lift * (1 - drop) : 0});
        V a = {tilt, yaw, roll};
        if (hero) {
          pos = world(V{F(i), F(j), 0} + V{0, 0, lift * (1 - drop)});
          a.y = 0;
        }
        F heat = exp(-abs(wave) * 10) + exp(-abs(t - hit) * 13);
        F sc = 1 - .13f * exp(-abs(wave) * 18);
        if (!boardFirst && hero && sec < 2.57f) {
          F u = sm((sec - .85f) / 1.72f);
          V rot = {-.23f - .2f * sin(clock * 1.7f), .24f * sin(clock * 1.86f),
                   -.26f + .29f * clock};
          F size = 1 + 10 * pow(1 - u, 2.f);
          V target = V{F(i), F(j), 0}.X(rot.x).Y(rot.y).Z(rot.z) * size +
                     V{.32f * sin(clock * 2), .28f * sin(clock * 3), 0};
          pos = target * (1 - u) + pos * u;
          a = rot * (1 - u) + a * u;
          sc = size;
        }
        if (age <= 0 && (hero || macro < .96))
          gem(pos, a, sc, color, hero ? 0 : h, heat, id);
        for (int m = 0; m < 13; m++) {
          V vel = {i * 1.82f + 12 * rnd() - 6, j * 1.82f + 12 * rnd() - 6,
                   10 * rnd() - 3};
          F b = rnd(), c = rnd();
          V p = pos + vel * age + V{0, -5 * age * age, 0};
          if (age > 0 && age < 1.35 && p.z < 11)
            gem(p, {b * 17 * age, c * 12 * age, c * 7 + age * 4},
                (.18f + b * .48f) * (1 - sm(age - .31f)),
                hero ? gold : (i < 0 ? pink : cyan), 0, heat, id + m, true);
        }
      }
    for (int i = 0; i < 2100; i++) {
      F ang = rnd() * 6.283f, v = rnd() * 850 + 120,
        start = i < 700 ? 3.58f : 5.04f;
      F u = t - start - rnd() * .54f;
      F len = v * u, r = rnd() * 2 + .6f;
      if (u > 0 && u < 1.65f) {
        V c = i % 4 ? gold : (cos(ang) < 0 ? pink : cyan);
        for (int j = 0; j < 7; j++) {
          F l = len - j * v * .003f;
          spark({360 + l * cos(ang), 640 + l * sin(ang) + 100 * u * u, 1}, r,
                c * ((7 - j) * .56f * sat(1.65f - u)));
        }
      }
    }
    for (F start : {3.6f, 5.22f}) {
      F u = t - start;
      if (u >= 0 && u < .65f)
        for (int i = 0; i < 2500; i++) {
          F a = i * .002514f;
          spark({360 + u * 1300 * cos(a), 640 + u * 980 * sin(a), 1}, 3,
                (cos(a) < 0 ? pink : cyan) * ((.65f - u) * 1.3f));
        }
    }
    // Reverse particle trajectories converge on the brand mask.
    if (sec > 8.2f && sec < 11.3f) {
      srand(33);
      for (int m = 0; m < 17500; m++) {
        int x = rand() % 720, y = rand() % 300 + 590;
        if (!mask[(y * 3/2) * W + x * 3/2])
          continue;
        F a = rnd() * 6.283f, v = rnd(), w = rnd();
        F f = 1 - sm((sec - 9.38f - v * .48f) / .99f);
        F dx = x - 360, dy = y - 700;
        F r = 520 * f * (.3f + w);
        V p = {360 + dx * cos(f * 3) - dy * sin(f * 3) + r * cos(a + f * 3),
               700 + dy * cos(f * 3) + dx * sin(f * 3) + r * sin(a + f * 3), 1};
        spark(p, 1.4f + 2 * w,
              (m % 3 ? gold : cyan) * (sm((sec - 8.2f) * 1.3f) *
                                       (1 - sm((sec - 10.66f) * 2)) * 1.8f),
              w > .96 ? 9 : 0);
      }
    }
    if (end > 0) {
      F back = sm((sec - 12.12f) / .88f);
      F s = .98f + .25f * (1 - end) + .04f * (t - 7);
      for (int i = -1; i <= 1; i++)
        for (int j = 0; j <= 1; j++)
          if (!j || !i) {
            V rot = {-.23f - .2f * sin(clock * 1.7f), .24f * sin(clock * 1.86f),
                     -.26f + .29f * clock};
            V a = V{-.32f + .14f * sin(t * 3), .25f * sin(t * 3), 0} *
                      (1 - back) +
                  rot * back;
            F sz = s * end * (1 - back) + 11.f * back * back;
            V pos = V{F(i), -F(j), 0}.X(a.x).Y(a.y).Z(a.z) * sz +
                    V{.32f * sin(clock * 2) * back,
                      2.34f * (1 - back) + .28f * sin(clock * 3) * back, 0};
            gem(pos, a, sz, gold, 0, 0, 25 + i * 7 - j);
          }
      for (int j = 0; j < H; j++)
        for (int i = 0; i < W; i++) {
          int k = j * W + i;
          F v = (1 - sm((sec - 12.1f) * 3)) * mask[k] / 255.f *
                sm((t - 6.44f - i * .0004f) * 3);
          if (v > 0)
            im[k] =
                im[k] * (1 - v) +
                (j > 1215 ? cyan : white) *
                    (v * (1.1f + 3 * sat(1 - abs(i / 1.5f - (t - 7.15f) * 730) / 65)));
        }
    }
    for (int k = 0; k < N; k++)
      im[k] = im[k] + white * (shock * .21f + burst * .14f);
    F flare = exp(-abs(sec - 6) * 11) + exp(-abs(sec - 7) * 11) +
              exp(-abs(sec - 10.82f) * 7);
    for (int j = 0; j < H; j++)
      for (int i = 0; i < W; i++) {
        int k = j * W + i;
        F x = (i - W/2) / (W*.5f), y = (j - H/2) / (H*.5f);
        im[k] = im[k] * (1 - .32f * (x * x + y * y)) +
                gold * (flare * 4 / (1 + sq((j - H/2) * .17f) + x * x * 5));
      }
    post();
  }
}
