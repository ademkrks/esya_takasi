import 'dart:async';

import 'package:esya_takas/ekranlar/teklifler_ekrani.dart';
import 'package:esya_takas/enumlar/kategori.dart';
import 'package:esya_takas/enumlar/teklif_durumu.dart';
import 'package:esya_takas/enumlar/urun_durumu.dart';
import 'package:esya_takas/modeller/ilan_modeli.dart';
import 'package:esya_takas/modeller/kullanici_modeli.dart';
import 'package:esya_takas/modeller/teklif_modeli.dart';
import 'package:esya_takas/saglayicilar/ilan_saglayici.dart';
import 'package:esya_takas/saglayicilar/kimlik_saglayici.dart';
import 'package:esya_takas/saglayicilar/teklif_saglayici.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  for (final ekranAcik in [true, false]) {
    testWidgets(
      ekranAcik
          ? 'kabul tamamlanınca ilanlar yenilenir ve bildirim gösterilir'
          : 'ekrandan ayrılınca ilanlar yenilenir ve bildirim gösterilmez',
      (tester) async {
        final ekranGorunur = ValueNotifier(true);
        final kimlikSaglayici = _SahteKimlikSaglayici();
        final ilanSaglayici = _SahteIlanSaglayici();
        final teklifSaglayici = _SahteTeklifSaglayici();
        addTearDown(ekranGorunur.dispose);
        addTearDown(kimlikSaglayici.dispose);
        addTearDown(ilanSaglayici.dispose);
        addTearDown(teklifSaglayici.dispose);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<KimlikSaglayici>.value(
                value: kimlikSaglayici,
              ),
              ChangeNotifierProvider<IlanSaglayici>.value(value: ilanSaglayici),
              ChangeNotifierProvider<TeklifSaglayici>.value(
                value: teklifSaglayici,
              ),
            ],
            child: MaterialApp(
              home: ValueListenableBuilder<bool>(
                valueListenable: ekranGorunur,
                builder: (_, gorunur, _) => gorunur
                    ? const TekliflerEkrani()
                    : const Scaffold(body: Text('Diğer ekran')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final kabulDugmesi = find.text('Kabul Et');
        await tester.ensureVisible(kabulDugmesi);
        await tester.pumpAndSettle();
        await tester.tap(kabulDugmesi);
        expect(teklifSaglayici.yeniDurum, TeklifDurumu.kabulEdildi);
        expect(ilanSaglayici.yenilemeSayisi, 0);

        if (!ekranAcik) {
          ekranGorunur.value = false;
          await tester.pumpAndSettle();
          expect(find.byType(TekliflerEkrani), findsNothing);
        }
        teklifSaglayici.kabulTamamlandi.complete();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(ilanSaglayici.yenilemeSayisi, 1);
        expect(
          find.text('Teklif kabul edildi.'),
          ekranAcik ? findsOneWidget : findsNothing,
        );
      },
    );
  }
}

class _SahteKimlikSaglayici extends ChangeNotifier implements KimlikSaglayici {
  @override
  final aktifKullanici = Kullanici(
    id: 'alici',
    adSoyad: 'Test Kullanıcı',
    eposta: 'alici@example.test',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SahteIlanSaglayici extends ChangeNotifier implements IlanSaglayici {
  int yenilemeSayisi = 0;

  @override
  Future<Ilan?> ilaniBul(String ilanId) async => Ilan(
    id: ilanId,
    kullaniciId: ilanId == 'hedef' ? 'alici' : 'gonderen',
    urunAdi: ilanId,
    aciklama: 'Açıklama',
    kategori: Kategori.kitap,
    urunDurumu: UrunDurumu.iyi,
    takasTercihi: 'Kitap',
    olusturmaTarihi: DateTime(2025),
  );

  @override
  Future<void> ilanlariyukle() async {
    yenilemeSayisi++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SahteTeklifSaglayici extends ChangeNotifier implements TeklifSaglayici {
  final kabulTamamlandi = Completer<void>();
  TeklifDurumu? yeniDurum;

  @override
  Future<List<Teklif>> gelenTeklifler(String kullaniciId) async => [
    Teklif(
      id: 'teklif',
      gonderenKullaniciId: 'gonderen',
      aliciKullaniciId: kullaniciId,
      hedefIlanId: 'hedef',
      teklifEdilenIlanId: 'takas',
      durum: yeniDurum ?? TeklifDurumu.beklemede,
      olusturmaTarihi: DateTime(2025),
    ),
  ];

  @override
  Future<List<Teklif>> gonderilenTeklifler(String kullaniciId) async => [];

  @override
  Future<void> teklifDurumunuGuncelle(Teklif teklif, TeklifDurumu durum) async {
    yeniDurum = durum;
    await kabulTamamlandi.future;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
