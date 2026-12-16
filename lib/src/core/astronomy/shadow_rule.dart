import 'dart:math' as math;

/// Aturan pembesaran bayangan Bumi untuk gerhana bulan.
enum ShadowRule {
  /// Danjon: radius = f1 / f2 (k = 1 + 1/85 - 1/594).
  danjon,

  /// Herald & Sinnott (2014): Bumi pepat + lapisan atmosfer 87 km.
  heraldSinnott,
}

/// Hasil radius bayangan dan setengah durasi tiap kontak.
/// Semua `...Awal` / `...Akhir` dalam jam, dihitung dari puncak gerhana
/// (nilai positif). `null` berarti kontak itu tidak terjadi.
class ShadowContacts {
  final double l1; // radius penumbra + semidiameter Bulan (saat puncak)
  final double l2; // radius umbra + semidiameter Bulan (saat puncak)
  final double l3; // radius umbra - semidiameter Bulan (saat puncak)

  final double? pAwal, pAkhir; // P1, P4
  final double? uAwal, uAkhir; // U1, U4
  final double? tAwal, tAkhir; // U2, U3

  const ShadowContacts({
    required this.l1,
    required this.l2,
    required this.l3,
    this.pAwal,
    this.pAkhir,
    this.uAwal,
    this.uAkhir,
    this.tAwal,
    this.tAkhir,
  });
}

/// Menghitung radius bayangan dan waktu kontak.
///
/// [t]   waktu puncak (jam dari T0), [x], [y], [f1c], [f2c], [smc], [hpc]
/// adalah koefisien polinomial elemen Bessel (derajat), dan [dc] koefisien
/// deklinasi Matahari dalam RADIAN (sama dengan `LunarBesselianResult.d`).
ShadowContacts shadowContacts({
  required ShadowRule rule,
  required double t,
  required List<double> x,
  required List<double> y,
  required List<double> f1c,
  required List<double> f2c,
  required List<double> smc,
  required List<double> hpc,
  required List<double> dc,
}) {
  const k = 1 + 1 / 85 - 1 / 594;
  const h = 0.0136; // 87 km dalam radius Bumi
  const rad = math.pi / 180;

  double poly(List<double> c, double u) =>
      c[0] + u * (c[1] + u * (c[2] + u * (c[3] + u * c[4])));

  double deriv(List<double> c, double u) =>
      c[1] + u * (2 * c[2] + u * (3 * c[3] + u * 4 * c[4]));

  // jenis: 1 = penumbra, 2 = umbra luar, 3 = umbra dalam (total)
  double radius(int jenis, double tv) {
    final a = poly(f1c, tv);
    final b = poly(f2c, tv);
    final s = poly(smc, tv);
    double p = a;
    double u = b;

    if (rule == ShadowRule.heraldSinnott) {
      final ss = (a - b) / 2; // semidiameter Matahari
      final hpm = poly(hpc, tv); // paralaks Bulan
      final ps = (a + b) / 2 - k * hpm; // paralaks Matahari

      final xt = poly(x, tv);
      final yt = poly(y, tv);
      final m = math.sqrt(xt * xt + yt * yt);
      final sp = m == 0 ? 0.0 : yt / m; // sin(psi)
      final dec = poly(dc, tv) / rad; // deklinasi Matahari (derajat)

      double r = 1 + h;
      for (int i = 0; i < 2; i++) {
        final f = ss - r * ps;
        final c = math.cos((dec + f * sp) * rad);
        r = 1 + h - 0.003353 * sp * sp * c * c;
      }

      p = r * hpm + ps + ss;
      u = r * hpm + ps - ss;
    }

    return jenis == 1
        ? p + s
        : jenis == 2
            ? u + s
            : u - s;
  }

  // setengah durasi; posisi dan radius dihitung pada saat kontak (iterasi)
  double? half(int jenis, int arah) {
    double tk = t;
    for (int i = 0; i < 5; i++) {
      final xt = poly(x, tk);
      final yt = poly(y, tk);
      final xp = deriv(x, tk);
      final yp = deriv(y, tk);
      final n2 = xp * xp + yp * yp;
      if (n2 == 0) return null;

      final l = radius(jenis, tk);
      final m = (xt * yp - yt * xp) / math.sqrt(n2);
      final q = l * l - m * m;
      if (q < 0) return null;

      tk += -(xt * xp + yt * yp) / n2 + arah * math.sqrt(q) / math.sqrt(n2);
    }
    return arah * (tk - t);
  }

  return ShadowContacts(
    l1: radius(1, t),
    l2: radius(2, t),
    l3: radius(3, t),
    pAwal: half(1, -1),
    pAkhir: half(1, 1),
    uAwal: half(2, -1),
    uAkhir: half(2, 1),
    tAwal: half(3, -1),
    tAkhir: half(3, 1),
  );
}
