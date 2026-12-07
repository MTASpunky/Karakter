# Karakter
Karakter Sistemi — Özellikler
3 Ana Mod (CJ Kıyafet, Erkek Skin, Kadın Skin): Oyuncular panel üzerinden CJ Kıyafet (Model 0) kombinasyonu yapabilir, Erkek Skin bölümünden hazır veya özel skin seçebilir ya da Kadın Skin bölümünden karakter belirleyebilir.

Detaylı CJ Kıyafet ve Vücut Ayarları: CJ modunda Üst, Pantolon, Ayakkabı, Saç/Sakal, Şapka, Gözlük, Saat ve Kolye parçaları ayrı ayrı düzenlenebilir. Ayrıca Zayıf, Normal, Atletik, Çok Kaslı ve İri / Kilolu gibi hazır vücut (fat / muscle) seçenekleri bulunur.

Manuel Skin ID Girişi ve Adım Butonları: Erkek Skin sekmesinde 1–312 aralığında istenilen Skin ID doğrudan yazılabilir, - ve + butonlarıyla sıradaki geçerli skinlere geçilebilir veya RASTGELE butonuyla anında kombin oluşturulabilir.

Ton Shader Desteği (ton.fx): Orijinal, Açık / Parlak, Sıcak / Bronz, Koyu / Siyah, Pastel Pembe, Buz Mavisi ve Altın / Krem gibi ton seçenekleri karakter üzerinde gerçek zamanlı shader efektiyle önizlenip uygulanabilir.

Liste Dosyaları ve Opsiyonel TXD/DFF Desteği: Skin listeleri ErkekListe.txt ve KadinListe.txt dosyalarından okunur; istenirse satır sonlarına .txd ve .dff dosya yolları eklenerek özel karakter modelleri yüklenebilir.

Kabin Kamerası ve Karakter Döndürme: Panel açıldığında oyuncu özel kabin konumuna/dimension'ına alınır ve kamera açısı ayarlanır. Karakter Sol, Ön, Arka, Sağ, ◀ / ▶ butonları, A/D veya yön tuşları ya da panel dışından fareyle sürükleyerek döndürülebilir.

Dosya Bazlı Kalıcı Kayıt ve Senkronizasyon: Karakter verileri config.lua içinde tanımlanan dosyaya (Karakter.dat) JSON olarak kaydedilir; sunucudaki diğer oyunculara ve sonradan giren/yakınlaşan oyunculara senkronize edilir.

Nasıl Çalışır? (Adım Adım Akış)
Komut veya Zorunlu Açılış: Oyuncu /kiyafet, /karakterayarla, /skinayarla veya /skindegistir komutlarını kullanarak (veya kaydı yoksa zorunlu modda) paneli açar.

Kabine Geçiş ve Kamera Ayarı: Sunucu tarafı oyuncunun önceki konumunu yedekler, donmuş halde kabin koordinatlarına/dimension'ına taşır ve istemcide kabin kamerası aktif hale gelir.

Özelleştirme ve Canlı Önizleme: Kullanıcı mod, parça, vücut preset'i, manuel Skin ID veya ton seçtikçe model, stat ve shader önizlemeleri anlık olarak güncellenir; karakter istenen açıya döndürülerek incelenir.

Kaydetme veya İptal: KAYDET butonuna basıldığında seçimler doğrulanır, Karakter.dat dosyasına yazılır, diğer oyuncularla senkronize edilir ve oyuncu önceki konumuna döndürülür. İPTAL veya ESC (zorunlu olmayan modda) ile değişiklik yapılmadan çıkış sağlanır.
-----------------------------
Kısa Tanıtım 
MTA:SA Karakter Sistemi
CJ kıyafet/vücut özelleştirme, Erkek & Kadın skin seçimi, manuel Skin ID girişi, ton shader efekti, kabin kamerası ile karakter döndürme ve ErkekListe.txt / KadinListe.txt üzerinden özel model (TXD/DFF) desteği sunan karakter paneli. Veriler hesap bazında dosyaya kalıcı olarak kaydedilir.

Panel Komutları: /kiyafet, /karakterayarla, /skinayarla, /skindegistir

Döndürme: A / D, yön tuşları, döndürme butonları veya panel dışında sürükleme

Kapatma / İptal: İPTAL veya ESC (zorunlu mod hariç)
<img width="1366" height="768" alt="mta-screen_2026-12-03_22-11-56" src="https://github.com/user-attachments/assets/e6e9ee21-4b10-4ca1-b200-53f4e7c79d9c" />
Video Link:https://www.blogger.com/video.g?token=AD6v5dw2APjbmESs7RnF3nVI2HXGV9NR24thwV5Nmizrc_rUP3mKIo0T80t5FHjsazffNYQNFRE7kBwSA4aZPDQYyx7ru_2MgJpNIJj0aeQVJkTGhSwxS9cupynO6IHqku8exGh8ZB0h&origin=mtaspunky.blogspot.com

"Projede eksikler ve hatalar olabilir, geliştiriciler dilediği gibi geliştirebilir. Başka özellikler de ekleyecektim ama vazgeçtim. Mevcut halini özgürce kullanabilirsiniz."

