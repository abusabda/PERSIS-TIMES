import '../core/prayer/waktu_salat.dart';
import '../core/prayer/prayer_method.dart';
import '../core/astronomy/julian_day.dart';
import '../model/salat/salat_status.dart';
import '../model/salat/salat_value.dart';
import '../model/salat/salat_daily_result.dart';
import 'calendar_service.dart';

class SalatService {
  final JulianDay _jd = JulianDay();

  SalatDailyResult waktuSalatHarian({
    required int tglM,
    required int blnM,
    required int thnM,
    required double gLon,
    required double gLat,
    required double elev,
    required double tmZn,
    required PrayerMethod prayerMethod, //opsi hm Subuh dan Isya
    int? ihtySubuh,
    int? ihtySyuruk,
    int? ihtyDuha,
    int? ihtyZuhur,
    int? ihtyAsar,
    int? ihtyMagrib,
    int? ihtyIsya,
    int? ihtyNisfu,

    /// null = deteksi otomatis dari tanggal (hanya dipakai untuk metode
    /// yang Isya-nya berbasis interval setelah Magrib, mis. Ummul Qura).
    bool? isRamadan,
  }) {
    final ws = WaktuSalat();

    SalatValue applyIhtiyath(SalatValue value, int iht) {
      if (value.status != SalatStatus.normal) return value;
      final newTime = ws.ihtiyathShalat(value.time!, iht);
      return SalatValue(time: newTime, status: SalatStatus.normal);
    }

    final subuh = applyIhtiyath(
      ws.subuh(tglM, blnM, thnM, gLon, gLat, tmZn, prayerMethod.hmSubuh),
      ihtySubuh ?? 0,
    );
    final syuruk = applyIhtiyath(
      ws.syuruk(tglM, blnM, thnM, gLon, gLat, elev, tmZn),
      ihtySyuruk ?? 0,
    );
    final duha = applyIhtiyath(
      ws.duha(tglM, blnM, thnM, gLon, gLat, elev, tmZn),
      ihtySyuruk ?? 0,
    );

    final zuhur = applyIhtiyath(
      ws.zuhur(tglM, blnM, thnM, gLon, tmZn),
      ihtyZuhur ?? 0,
    );
    final asar = applyIhtiyath(
      ws.asar(tglM, blnM, thnM, gLon, gLat, tmZn),
      ihtyAsar ?? 0,
    );
    final magrib = applyIhtiyath(
      ws.magrib(tglM, blnM, thnM, gLon, gLat, elev, tmZn),
      ihtyMagrib ?? 0,
    );

    // ISYA
    // - Metode berbasis sudut: dihitung dari ketinggian Matahari (hmIsya).
    // - Metode berbasis interval (Ummul Qura): Magrib + 90 menit,
    //   atau + 120 menit pada bulan Ramadan.
    SalatValue isya;
    if (prayerMethod.isyaBerbasisInterval) {
      // Magrib mentah (sebelum ihtiyath), supaya tepat 90/120 menit.
      final magribRaw = ws.magrib(tglM, blnM, thnM, gLon, gLat, elev, tmZn);
      if (!magribRaw.isNormal) {
        isya = magribRaw;
      } else {
        final ramadan = isRamadan ?? _isRamadanMalam(tglM, blnM, thnM);
        final menit = ramadan
            ? (prayerMethod.isyaMenitSetelahMagribRamadan ??
                  prayerMethod.isyaMenitSetelahMagrib!)
            : prayerMethod.isyaMenitSetelahMagrib!;
        isya = applyIhtiyath(
          SalatValue(
            time: magribRaw.time! + menit / 60.0,
            status: SalatStatus.normal,
          ),
          ihtyIsya ?? 0,
        );
      }
    } else {
      isya = applyIhtiyath(
        ws.isya(tglM, blnM, thnM, gLon, gLat, tmZn, prayerMethod.hmIsya),
        ihtyIsya ?? 0,
      );
    }

    final nisfu = applyIhtiyath(
      ws.nisfuLail(
        tglM,
        blnM,
        thnM,
        gLon,
        gLat,
        elev,
        tmZn,
        prayerMethod: prayerMethod,
      ),
      ihtyMagrib ?? 0,
    );

    return SalatDailyResult(
      subuh: subuh,
      syuruk: syuruk,
      duha: duha,
      zuhur: zuhur,
      asar: asar,
      magrib: magrib,
      isya: isya,
      nisfuLail: nisfu,
    );
  }

  /// Apakah malam setelah Magrib pada tanggal Masehi ini sudah Ramadan?
  /// Hari Hijriah dimulai saat Magrib, jadi Isya pada sore tanggal D
  /// termasuk tanggal Hijriah D+1.
  bool _isRamadanMalam(int tgl, int bln, int thn) {
    try {
      final besok = DateTime(thn, bln, tgl).add(const Duration(days: 1));
      final raw = CalendarService().serviceKalenderHijriahMABIMS(
        besok.day,
        besok.month,
        besok.year,
      );
      final parts = raw.split('|');
      final teks = (parts.length > 1 ? parts[1] : raw).toLowerCase();
      return teks.contains('ramad'); // Ramadan / Ramadhan
    } catch (_) {
      return false;
    }
  }

  //SALAT TAHUNAN ATAU RANGE

  List<Map<String, dynamic>> getSalatRange({
    required int tglAwal,
    required int blnAwal,
    required int thnAwal,
    required int tglAkhir,
    required int blnAkhir,
    required int thnAkhir,
    required double gLon,
    required double gLat,
    required double elev,
    required double tmZn,
    required PrayerMethod prayerMethod,
    int? ihtySubuh,
    int? ihtySyuruk,
    int? ihtyDuha,
    int? ihtyZuhur,
    int? ihtyAsar,
    int? ihtyMagrib,
    int? ihtyIsya,
    int? ihtyNisfu,
  }) {
    final List<Map<String, dynamic>> results = [];

    final jdStart = _jd.kmjd(tglAwal, blnAwal, thnAwal, 12.0, tmZn);
    final jdEnd = _jd.kmjd(tglAkhir, blnAkhir, thnAkhir, 12.0, tmZn);

    for (double jd = jdStart; jd <= jdEnd; jd += 1.0) {
      final int tgl = int.parse(_jd.jdkm(jd, tmZn, "TGL"));
      final int bln = int.parse(_jd.jdkm(jd, tmZn, "BLN"));
      final int thn = int.parse(_jd.jdkm(jd, tmZn, "THN"));

      // isRamadan tidak diisi: dideteksi otomatis per hari.
      final daily = waktuSalatHarian(
        tglM: tgl,
        blnM: bln,
        thnM: thn,
        gLon: gLon,
        gLat: gLat,
        elev: elev,
        tmZn: tmZn,
        prayerMethod: prayerMethod,
        ihtySubuh: ihtySubuh,
        ihtySyuruk: ihtySyuruk,
        ihtyZuhur: ihtyZuhur,
        ihtyAsar: ihtyAsar,
        ihtyMagrib: ihtyMagrib,
        ihtyIsya: ihtyIsya,
      );

      results.add({
        "jd": jd,
        "subuh": daily.subuh.isNormal
            ? daily.subuh.time
            : daily.subuh.status.name,
        "syuruk": daily.syuruk.isNormal
            ? daily.syuruk.time
            : daily.syuruk.status.name,
        "duha": daily.duha.isNormal ? daily.duha.time : daily.duha.status.name,
        "zuhur": daily.zuhur.isNormal
            ? daily.zuhur.time
            : daily.zuhur.status.name,
        "asar": daily.asar.isNormal ? daily.asar.time : daily.asar.status.name,
        "magrib": daily.magrib.isNormal
            ? daily.magrib.time
            : daily.magrib.status.name,
        "isya": daily.isya.isNormal ? daily.isya.time : daily.isya.status.name,
        "nisfuLail": daily.nisfuLail.isNormal
            ? daily.nisfuLail.time
            : daily.nisfuLail.status.name,
      });
    }

    return results;
  }
}
