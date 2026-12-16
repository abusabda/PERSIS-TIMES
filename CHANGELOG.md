## 1.0.50
- Perbaikan default pilihan gerhana bulan

## 1.0.49
- Menambahkan lisensi MIT.
- Memperbaiki perhitungan puncak gerhana Matahari global (ρ₀, l1, l2).
- Memperbaiki penggunaan ΔT pada ephemeris, azimut, dan altitude.
- Memperbaiki tanggal kontak yang melewati pergantian hari.

## 1.0.48
- perbaikan kode Bessel gerhana dan penambahan pilihan Herald&Sinnot.

## 1.0.47
- sedikit perbaikian di data Matahari dan Bulan karena salah ketik.

## 1.0.46
- penambahan kriteria waktu salat ummul qura

## 1.0.45
- penambahan method phase bulan dengan input JD
## 1.0.44
- penambahan method JDKH, KHCJDN, CJDNKH

## 1.0.43
- perbaikan kode durasi gerhana Matahari

## 1.0.42
- perbaikan kode dhhm

## 1.0.41

- perbaikan kode konversi masehi hijri ummul qura dan MABISM untuk kasus ijtimak mepet mendekati jam 24.

## 1.0.40

- perbaikan kode bayangan kiblat harian

## 1.0.39

- mengkondisikan untuk gerhana global jenis partial tidak menghitung durasi totalitas dan lebar lintasan.

## 1.0.38

- Dalam ghurub bulan dimasukkan koreksi Dip pada rumus ketinggian bulan, seperti dalam Accurate Times 
  h0 = -(34 / 60) + 0.7275 * pi - 0.0353 * math.sqrt(elev);

## 1.0.37

- penambahan cache pada LBR algoritma Jean Meeus

## 1.0.36

- penambahan cache pada LBR algoritma VSOP87 dan ELPMPP02

## 1.0.35

- penambahan algoritma Jean Meeus- Astronomical Alghortithm 2nd

## 1.0.34

- update export library Persis Times

## 1.0.33

- update service peta visibilitas hilal

## 1.0.32

- penambahan service peta visibilitas hilal

## 1.0.31

- perbaikan altitude matahari pada solar eclipse local per range

## 1.0.30

- perbaikan solar eclipse global per range


## 1.0.29

- perbaikan solar eclipse service

## 1.0.28

- perbaikan class safe math.

## 1.0.27

- perubahan istilah durasiTotal ke durasiTotalitas untuk konsistensi.

## 1.0.26

- perubahan durasi gerhana matahari global dari satuan menit jadi satuan jam

## 1.0.25

- perbaikan kode gerhana matahari lokal dan gerhana matahari lokal per range

## 1.0.24

- perbaikan kode gerhana matahari global dan gerhana matahari global per range

## 1.0.23

- Perbaikan kode gerhana Matahari lokal dan global per range

## 1.0.22

- Perbaikan kode gerhana bulan lokal dan global per range

## 1.0.21

- Perbaikan kode gerhana bulan lokal per range

## 1.0.20

- Kode Moon Rise, Transit, Set, tidak menggunakan koreksi DIP.

## 1.0.19

- export method dynamical time

## 1.0.18

- perubah kode dddms 

## 1.0.17

- perubah kode dddms

## 1.0.16

- penambahan deltaTOverride di Class SunService dan MoonService, bila deltaTOverride tidak di tulis, maka otomatis menghitung dengan deltaT rumus pendekatan.

## 1.0.15

- penambahan moon rise, transit dan set pada moon service

## 1.0.14

- penambahan equation of time pada sun service

## 1.0.13

- perbaikan kode ABQ

## 1.0.12

- perbaikan kode Fraction Illumination

## 1.0.11

- perbaikan kode Sunset

## 1.0.10

- perbaikan kode desimal year untuk deltaT

## 1.0.9

- penggantian kode desimal year untuk deltaT

## 1.0.8

- Perbaikan kode waktu salat subuh dan Isya dengan input tinggi matahari optional


## 1.0.7

- Perbaikan kode waktu salat harian dan tahunan/range


## 1.0.6

- Perbaikan kode ihtiyath dalam waktu salat harian dan tahunan/range


## 1.0.5

- Penambahan kode kalender Ummul Qura

## 1.0.4

- Penambahan nama pembuat untuk pub dev

## 1.0.3

- Perbaikan kesalahan kode kalender KHGT/IR Turki

## 1.0.2

- Perbaikan kode format dhhm
- Perbaikan kode kalender KHGT/IR Turki

## 1.0.1

- Improved README with scientific documentation
- Added explanation of VSOP87D solar model
- Added explanation of ELPMPP02 lunar theory
- Documentation improvements

## 1.0.0

- Initial release
- Astronomical calculations for Islamic prayer times
- Qibla direction computation
- Hijri calendar conversion
- Eclipse estimation