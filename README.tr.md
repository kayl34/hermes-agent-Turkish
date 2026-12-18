# Hermes Agent Türkçe Dil Paketi

**Sürüm 1.0.6 — Hermes Agent v1.0.6 için · Ücretsiz · Açık kaynak (MIT)**
Çeviri ve geliştirme: **İlkay Engin — Kayl Turkish**
English: [README.md](README.md)

Hermes Agent Desktop uygulaması için ücretsiz, bağımsız bir topluluk çalışması olan Türkçe çeviri
(Hermes Agent: [Nous Research](https://github.com/NousResearch/hermes-agent)). Nous Research ile bağlantılı değildir ve onlar tarafından onaylanmamıştır.
Hermes Agent ve adı özgün geliştiricilerine aittir; bkz. *Lisans*.

## Neler var
- **Ayarlar → Görünüm → Dil** bölümünden seçilebilen Türkçe; yeni Desktop arayüzünde çalışır ve yeniden başlatmada korunur.
- 7.759 çevrilmiş metin; yeni arayüz terimleri dahil (Sohbetler, Ajanlar, Kitaplık, Rutinler, Makineler).
- Uygulamanın koda gömdüğü metinlerin (mesaj kutusu önerileri, açılış bildirimleri, MCP sağlık bildirimi…) çevrilebilmesi için yedi küçük Desktop yaması.

## Desteklenen sürüm ve sistemler
| | Destek |
|---|---|
| Hermes Agent | **Yalnızca v1.0.6** (paket sürümü her zaman Hermes sürümüyle aynıdır). Kurulum başka sürümleri reddeder. |
| Windows 10/11 x64 | Kur.bat / Kaldir.bat, algılama, sürüm denetimi, kurulum ve kaldırma — Hermes v1.0.6 kurulumunda test edildi. Dil paketi + yamalar + kaynaktan Desktop derlemesi test edildi. Hazır (kaynaksız) Desktop'ta paket, Hermes'in kendi `locales` yükleyicisine dayanır (v1.0.6 kaynağında doğrulandı); ayrı bir hazır kurulumda **çalıştırılmadı** |
| Linux | Hermes v1.0.6 arka ucunda dil paketi — test edildi (`install.sh` yalnızca geçici klasörde denendi). Desktop derlemesi: test edilmedi |
| macOS | Yalnızca dil paketi — test edilmedi |

## Kurulum (Windows) — çift tıklayın
1. Paketi indirip bir klasöre açın (ZIP içinden doğrudan çalıştırmayın).
2. **`Kur.bat`** dosyasına çift tıklayın. Hermes'in konumunu ve sürümünü kendisi bulur; sürüm v1.0.6 değilse hiçbir şey yapmaz.
3. "Dili şimdi Türkçe yapayım mı?" sorusuna **E** deyin (ya da sonra Ayarlar → Görünüm → Dil'den seçin).
4. Hermes'i (arka ucu dahil) tamamen kapatıp yeniden açın.

Python, Node.js veya başka bir araç gerekmez; terminal komutu yazmazsınız. Kurulum yalnızca Hermes klasörünüzdeki `locales` içine bir dosya yazar.
Bu yöntem **hazır (kurulumlu) Hermes Desktop** içindir: Hermes dil paketlerini `locales` klasöründen kendisi okur, kaynak koddan kurmak gerekmez.

**Uzak Hermes (VPS vb.) kullanıyorsanız:** dil paketi Hermes'in çalıştığı makineye kurulur (Linux için `install.sh`), Desktop'a değil.

**Kaldırma:** `Kaldir.bat` — paketi kaldırır, dili geri alır, yamaları (varsa) geri alır.

### İleri düzey (kaynak koddan kuranlar)
Ek Desktop yamaları (mesaj kutusu önerileri, açılış bildirimlerinin dili vb.) yalnızca Hermes'i git klasöründen kurup kendiniz derlediyseniz uygulanabilir:
`powershell -ExecutionPolicy Bypass -File .\install.ps1 -Patches -Build` (git, node, pnpm gerekir). Yamasız kurulumda bu birkaç metin İngilizce kalabilir.

## Verileriniz
Kurulum yalnızca Hermes klasörünüzdeki `locales/tr.desktop.yaml` dosyasını (+ küçük bir işaret dosyası) yazar ve isteğe bağlı olarak Desktop kaynak dosyalarını yamalar.
Sohbetlerinize, hafızanıza, `config.yaml`, API anahtarlarına, tokenlara ve skill'lerinize dokunmaz, hiçbir şey dışarı gönderilmez.

## Bilinen sınırlar
- Hermes güncellenince yeni paket sürümü gerekir; sürüm uyuşmazsa kurulum uyarır.
- Bazı metinler İngilizce kalır: üç koşullu anahtar, ilk kurulum karşılama metinleri ve bazı Hermes Cloud ekranları.
- Ajan adından sonraki Türkçe ekler (“Hermes'e …”) varsayılan ada göre yazılmıştır.

## Çevirmenler için
`source/` çeviri kaynaklarını, `source/tools/build_pack.py` ise `pack/tr.desktop.yaml` dosyasını yeniden üretir. Katkılar (pull request) açıktır.

## Lisans ve krediler
- Bu paket: MIT, © 2026 İlkay Engin — Kayl Turkish (`LICENSE`).
- Hermes Agent: MIT, © 2025 Nous Research. Özgün lisans (fork'lar için üçüncü taraf kimlik bilgisi notu dahil) `HERMES-AGENT-LICENSE.txt` dosyasındadır ve paketin her kopyasıyla birlikte kalmalıdır. Hermes Agent'ın tüm hakları özgün geliştiricilerine aittir.
- Çeviri ve geliştirme kredisi: **İlkay Engin — Kayl Turkish**.
## Sorumluluk reddi ve test sınırları

Bu yazılım MIT lisansı altında ücretsiz olarak sunulan bağımsız bir topluluk çalışmasıdır.

Yazılım olduğu gibi, herhangi bir garanti verilmeden sunulmaktadır. Yürürlükteki yasaların izin verdiği ölçüde geliştirici, kullanımdan doğan zararlardan sorumlu değildir.

Kurulumdan önce verilerinizi yedekleyiniz.

Windows 10 üzerinde Hermes v1.0.6 kaynak derlemesiyle test edilmiştir. Windows 11, MSIX ve hazır kurulum paketleri henüz test edilmemiştir.

Kullanıcının onayıyla kurucu, config.yaml dosyasındaki dil ayarını değiştirebilir.

Gelecekteki uyumluluk, güncelleme ve teknik destek garanti edilmez.
