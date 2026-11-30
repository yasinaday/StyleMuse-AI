// Native-only copy absent from the approved web phrase table.
// Columns: en, de, ru, ar, fr, hi, zh, ja.
const nativePhrases = <String, String>{
  'Hesabımın silinmesini talep et':
      'Request account deletion|Kontolöschung beantragen|Запросить удаление аккаунта|طلب حذف حسابي|Demander la suppression de mon compte|खाता हटाने का अनुरोध करें|申请删除账号|アカウントの削除を申請',
  'Uygulama sürümü':
      'App version|App-Version|Версия приложения|إصدار التطبيق|Version de l’application|ऐप संस्करण|应用版本|アプリのバージョン',
  'Profil mankeni':
      'Profile model|Profilmodell|Модель профиля|عارضة الملف الشخصي|Mannequin du profil|प्रोफ़ाइल मॉडल|个人资料模特|プロフィールのモデル',
  'Manken {n}':
      'Model {n}|Modell {n}|Модель {n}|عارضة {n}|Mannequin {n}|मॉडल {n}|模特 {n}|モデル {n}',
  'Kurtar':
      'Recover|Wiederherstellen|Восстановить|استرداد|Récupérer|पुनर्प्राप्त करें|恢复|復元',
  'Hatalar ve bildirimler':
      'Errors and notifications|Fehler und Benachrichtigungen|Ошибки и уведомления|الأخطاء والإشعارات|Erreurs et notifications|त्रुटियाँ और सूचनाएँ|错误和通知|エラーと通知',
  'Jeton bakiyeleri':
      'Token balances|Token-Guthaben|Баланс токенов|أرصدة الرموز|Soldes de jetons|टोकन बैलेंस|点数余额|トークン残高',
  'Bilinmiyor': 'Unknown|Unbekannt|Неизвестно|غير معروف|Inconnu|अज्ञात|未知|不明',
  'Durumu yenile':
      'Refresh status|Status aktualisieren|Обновить статус|تحديث الحالة|Actualiser l’état|स्थिति रीफ़्रेश करें|刷新状态|状態を更新',
  'Jeton adedi (1–10000)':
      'Token amount (1–10000)|Token-Anzahl (1–10000)|Число токенов (1–10000)|عدد الرموز (1–10000)|Nombre de jetons (1–10000)|टोकन संख्या (1–10000)|点数数量（1–10000）|トークン数（1～10000）',
  'Replicate kalan kredi (USD)':
      'Replicate remaining credit (USD)|Replicate-Restguthaben (USD)|Остаток Replicate (USD)|رصيد Replicate المتبقي (USD)|Crédit Replicate restant (USD)|Replicate बचा क्रेडिट (USD)|Replicate剩余额度（USD）|Replicate残高（USD）',
  'Replicate notunu kaydet':
      'Save Replicate note|Replicate-Notiz speichern|Сохранить заметку Replicate|حفظ ملاحظة Replicate|Enregistrer la note Replicate|Replicate नोट सहेजें|保存Replicate备注|Replicateメモを保存',
  'fal.ai bakiyesini sorgula':
      'Check fal.ai balance|fal.ai-Guthaben abfragen|Проверить баланс fal.ai|الاستعلام عن رصيد fal.ai|Consulter le solde fal.ai|fal.ai बैलेंस जाँचें|查询fal.ai余额|fal.ai残高を確認',
  '6 haneli kod girin.':
      'Enter a 6-digit code.|6-stelligen Code eingeben.|Введите 6-значный код.|أدخل رمزاً من 6 أرقام.|Saisissez un code à 6 chiffres.|6 अंकों का कोड डालें।|请输入6位验证码。|6桁のコードを入力してください。',
  'Jeton bakiyesi':
      'Token balance|Token-Guthaben|Баланс токенов|رصيد الرموز|Solde de jetons|टोकन बैलेंस|点数余额|トークン残高',
  'Bakiye alınamadı':
      'Could not retrieve balance|Guthaben nicht abrufbar|Не удалось получить баланс|تعذّر جلب الرصيد|Solde indisponible|बैलेंस नहीं मिला|无法获取余额|残高を取得できませんでした',
  'Devam etmeye hazır.':
      'Ready to continue.|Bereit zum Fortsetzen.|Можно продолжить.|جاهز للمتابعة.|Prêt à continuer.|जारी रखने के लिए तैयार।|可以继续。|続行できます。',
  'Başarısız ve yarım kalan işler':
      'Failed and unfinished jobs|Fehlgeschlagene und offene Aufträge|Неудачные и незавершённые задания|المهام الفاشلة وغير المكتملة|Tâches échouées et inachevées|विफल और अधूरे कार्य|失败和未完成的任务|失敗・未完了のジョブ',
  'Analiz geçmişi ve iş ayrıntıları':
      'Analysis history and job details|Analyseverlauf und Auftragsdetails|История анализа и сведения о заданиях|سجل التحليل وتفاصيل المهام|Historique des analyses et détails|विश्लेषण इतिहास और कार्य विवरण|分析历史和任务详情|分析履歴とジョブ詳細',
  'Parça kimliği, maske ve sağlayıcı eşleşmesi':
      'Item identity, mask and provider matching|Artikel-, Masken- und Anbieterzuordnung|Сопоставление предметов, масок и провайдеров|مطابقة القطع والأقنعة ومزودي الخدمة|Correspondance des articles, masques et fournisseurs|आइटम, मास्क और प्रदाता मिलान|物品、蒙版和服务商匹配|アイテム・マスク・プロバイダーの対応',
  'İşlem maliyet defteri':
      'Operation cost ledger|Kostenbuch der Vorgänge|Журнал стоимости операций|سجل تكاليف العمليات|Registre des coûts des opérations|कार्य लागत लेखा|操作费用账本|処理コスト台帳',
  'Jeton yükleme geçmişi':
      'Token credit history|Token-Gutschriften|История пополнений токенов|سجل إضافة الرموز|Historique des crédits de jetons|टोकन जोड़ने का इतिहास|点数充值历史|トークン追加履歴',
  'Bağlantı durumu ve güvenli ayarlar':
      'Connection status and safe settings|Verbindung und sichere Einstellungen|Состояние подключения и безопасные настройки|حالة الاتصال والإعدادات الآمنة|Connexion et paramètres sécurisés|कनेक्शन स्थिति और सुरक्षित सेटिंग|连接状态和安全设置|接続状態と安全な設定',
  'Bu sayfa için doğrulanmış yönetici oturumu gerekir. Çıkıp doğru hesapla yeniden giriş yapın.':
      'This page requires a verified administrator session. Sign out and sign in with the correct account.|Diese Seite erfordert eine bestätigte Admin-Sitzung. Mit dem richtigen Konto neu anmelden.|Требуется подтверждённая сессия администратора. Войдите с нужным аккаунтом.|تتطلب هذه الصفحة جلسة مدير موثقة. سجّل الخروج ثم ادخل بالحساب الصحيح.|Une session administrateur vérifiée est nécessaire. Reconnectez-vous avec le bon compte.|इस पेज के लिए सत्यापित व्यवस्थापक सत्र चाहिए। सही खाते से फिर लॉगिन करें।|此页面需要已验证的管理员会话。请退出并使用正确的账号登录。|確認済みの管理者セッションが必要です。正しいアカウントでログインし直してください。',
  'Son 50 iş ve sınırlı işlem geçmişi. Maskeler ve kategoriler anlamsal olarak doğrulanmış değildir. Yenileme ücretli çıkarım başlatmaz.':
      'Last 50 jobs and limited operation history. Masks and categories are not semantically verified. Refresh does not start paid inference.|Letzte 50 Aufträge und begrenzter Verlauf. Masken und Kategorien sind nicht semantisch geprüft. Aktualisieren startet keine kostenpflichtige KI.|Последние 50 заданий и ограниченная история. Маски и категории семантически не проверены. Обновление не запускает платный ИИ.|آخر 50 مهمة وسجل محدود. لم تُتحقق دلالياً الأقنعة والفئات. التحديث لا يبدأ معالجة مدفوعة.|50 dernières tâches et historique limité. Masques et catégories non vérifiés sémantiquement. Actualiser ne lance aucune inférence payante.|पिछले 50 कार्य और सीमित इतिहास। मास्क और श्रेणियाँ अर्थ की दृष्टि से सत्यापित नहीं हैं। रीफ़्रेश से सशुल्क एआई नहीं चलता।|最近50个任务和有限操作记录。蒙版和分类未经语义验证。刷新不会启动付费推理。|直近50件と限定された処理履歴です。マスクと分類の意味的な検証は未実施です。更新で有料推論は開始されません。',
  'Satın alma değildir. Yalnızca mevcut e-posta onaylı yönetici yükleme akışı.':
      'This is not a purchase. Existing email-approved administrator credit flow only.|Kein Kauf. Nur bestehende, per E-Mail bestätigte Admin-Gutschrift.|Это не покупка. Только пополнение администратором с подтверждением по почте.|ليست عملية شراء. فقط مسار إضافة الرصيد الحالي بموافقة المدير عبر البريد.|Ce n’est pas un achat. Crédit administrateur existant confirmé par e-mail uniquement.|यह खरीदारी नहीं है। केवल ईमेल से स्वीकृत व्यवस्थापक टोकन जोड़ने की प्रक्रिया है।|这不是购买。仅限现有的邮件确认管理员充值流程。|購入ではありません。既存のメール承認済み管理者追加フローのみです。',
  'Replicate kaydı 24 saatlik yönetici notudur; çıkarım izni veya gerçek ödeme değildir.':
      'The Replicate record is a 24-hour administrator note, not inference permission or a payment.|Der Replicate-Eintrag ist eine 24-Stunden-Adminnotiz, keine KI-Freigabe oder Zahlung.|Запись Replicate — заметка администратора на 24 часа, а не разрешение ИИ или платёж.|سجل Replicate ملاحظة مدير لمدة 24 ساعة، وليس إذن معالجة أو دفعاً.|L’enregistrement Replicate est une note admin de 24 heures, pas une autorisation d’inférence ni un paiement.|Replicate रिकॉर्ड 24 घंटे का व्यवस्थापक नोट है, न एआई अनुमति न भुगतान।|Replicate记录是24小时管理员备注，并非推理许可或付款。|Replicate記録は24時間の管理者メモであり、推論許可や支払いではありません。',
  'Mevcut dolap korunur. StyleMuse ürün paketini içe aktarın.':
      'Your wardrobe is preserved. Import a StyleMuse product package.|Der Kleiderschrank bleibt erhalten. StyleMuse-Produktpaket importieren.|Гардероб сохранится. Импортируйте пакет товаров StyleMuse.|ستُحفظ الخزانة الحالية. استورد حزمة منتجات StyleMuse.|Le dressing est conservé. Importez un paquet de produits StyleMuse.|मौजूदा अलमारी सुरक्षित रहेगी। StyleMuse उत्पाद पैकेज आयात करें।|现有衣橱将保留。请导入StyleMuse商品包。|既存のクローゼットは保持されます。StyleMuse製品パッケージを読み込んでください。',
  'Ürün paketi seçicisi bu kurulumda bağlı değil.':
      'The product package picker is unavailable in this installation.|Die Produktpaketauswahl ist hier nicht verfügbar.|Выбор пакета товаров недоступен в этой установке.|منتقي حزمة المنتجات غير متاح في هذا التثبيت.|Le sélecteur de paquet est indisponible dans cette installation.|इस इंस्टॉलेशन में उत्पाद पैकेज चुनना उपलब्ध नहीं है।|此安装版本未连接商品包选择器。|この環境では製品パッケージ選択を利用できません。',
  'Ürün paketini içe aktar':
      'Import product package|Produktpaket importieren|Импортировать пакет товаров|استيراد حزمة منتجات|Importer un paquet de produits|उत्पाद पैकेज आयात करें|导入商品包|製品パッケージを読み込む',
  'Gizli anahtarlar, oturum çerezleri, doğrulama kodları ve kaynak fotoğraflar rapora dahil edilmez. Android yetkilendirmesi mevcut Google hesabını kullanır.':
      'Secrets, session cookies, verification codes and source photos are excluded from the report. Android authorization uses the current Google account.|Geheimnisse, Sitzungscookies, Codes und Quellfotos sind ausgeschlossen. Android nutzt das aktuelle Google-Konto.|Секреты, cookie, коды и исходные фото не входят в отчёт. Android использует текущий аккаунт Google.|لا يتضمن التقرير الأسرار أو ملفات الجلسات أو رموز التحقق أو الصور الأصلية. يستخدم Android حساب Google الحالي.|Secrets, cookies, codes et photos sources sont exclus. Android utilise le compte Google actuel.|रिपोर्ट में गुप्त कुंजियाँ, सत्र कुकी, कोड और मूल फ़ोटो शामिल नहीं हैं। Android मौजूदा Google खाते का उपयोग करता है।|报告不包含密钥、会话Cookie、验证码或原始照片。Android授权使用当前Google账号。|秘密情報、セッションCookie、認証コード、元写真は報告に含みません。Android認証は現在のGoogleアカウントを使用します。',
  'Replicate (son manuel kayıt)':
      'Replicate (last manual record)|Replicate (letzter manueller Eintrag)|Replicate (последняя ручная запись)|Replicate (آخر سجل يدوي)|Replicate (dernier relevé manuel)|Replicate (अंतिम मैन्युअल रिकॉर्ड)|Replicate（最近手动记录）|Replicate（最新の手動記録）',
  'Replicate · Son manuel kayıt sorgulanmadı':
      'Replicate · Last manual record not checked|Replicate · Letzter manueller Eintrag nicht abgefragt|Replicate · Ручная запись не запрошена|Replicate · لم يُستعلم عن آخر سجل يدوي|Replicate · Dernier relevé manuel non consulté|Replicate · अंतिम मैन्युअल रिकॉर्ड नहीं जाँचा|Replicate · 尚未查询手动记录|Replicate · 手動記録は未確認',
  'fal.ai · Henüz sorgulanmadı':
      'fal.ai · Not checked yet|fal.ai · Noch nicht abgefragt|fal.ai · Ещё не запрошено|fal.ai · لم يُستعلم بعد|fal.ai · Pas encore consulté|fal.ai · अभी जाँचा नहीं गया|fal.ai · 尚未查询|fal.ai · 未確認',
  'Son Replicate kaydını getir':
      'Get latest Replicate record|Letzten Replicate-Eintrag abrufen|Получить последнюю запись Replicate|جلب آخر سجل Replicate|Obtenir le dernier relevé Replicate|अंतिम Replicate रिकॉर्ड लाएँ|获取最新Replicate记录|最新のReplicate記録を取得',
  'Replicate bakiyem':
      'My Replicate balance|Mein Replicate-Guthaben|Мой баланс Replicate|رصيدي في Replicate|Mon solde Replicate|मेरा Replicate बैलेंस|我的Replicate余额|Replicate残高',
  'fal.ai bakiyem':
      'My fal.ai balance|Mein fal.ai-Guthaben|Мой баланс fal.ai|رصيدي في fal.ai|Mon solde fal.ai|मेरा fal.ai बैलेंस|我的fal.ai余额|fal.ai残高',
  'Bakiye sayfası tarayıcıda açılamadı.':
      'Could not open the balance page in the browser.|Die Guthabenseite konnte nicht geöffnet werden.|Не удалось открыть страницу баланса.|تعذّر فتح صفحة الرصيد في المتصفح.|Impossible d’ouvrir la page du solde.|ब्राउज़र में बैलेंस पेज नहीं खुल सका।|无法在浏览器中打开余额页面。|ブラウザーで残高ページを開けませんでした。',
  '1–10000 arasında tam sayı girin.':
      'Enter a whole number from 1 to 10000.|Ganze Zahl von 1 bis 10000 eingeben.|Введите целое число от 1 до 10000.|أدخل عدداً صحيحاً من 1 إلى 10000.|Saisissez un entier de 1 à 10000.|1 से 10000 के बीच पूर्णांक डालें।|请输入1到10000之间的整数。|1～10000の整数を入力してください。',
  'Geçerli USD tutarı girin (0–100000).':
      'Enter a valid USD amount (0–100000).|Gültigen USD-Betrag eingeben (0–100000).|Введите сумму в USD (0–100000).|أدخل مبلغ USD صالحاً (0–100000).|Saisissez un montant USD valide (0–100000).|मान्य USD राशि डालें (0–100000)।|请输入有效的美元金额（0–100000）。|有効な米ドル金額を入力してください（0～100000）。',
  'Doğrulama kodu yönetici e-postasına gönderildi. Kod 5 dakika geçerlidir.':
      'Code sent to the administrator email. Valid for 5 minutes.|Code an die Admin-E-Mail gesendet. 5 Minuten gültig.|Код отправлен на почту администратора. Действует 5 минут.|أُرسل الرمز إلى بريد المدير. صالح لمدة 5 دقائق.|Code envoyé à l’e-mail administrateur. Valable 5 minutes.|कोड व्यवस्थापक ईमेल पर भेजा गया। 5 मिनट तक मान्य है।|验证码已发送至管理员邮箱，5分钟内有效。|管理者メールにコードを送信しました。有効期限は5分です。',
  'Güvenli rapor kopyalandı.':
      'Safe report copied.|Sicherer Bericht kopiert.|Безопасный отчёт скопирован.|نُسخ التقرير الآمن.|Rapport sécurisé copié.|सुरक्षित रिपोर्ट कॉपी हुई।|安全报告已复制。|安全なレポートをコピーしました。',
  'Kayıt': 'Record|Eintrag|Запись|سجل|Enregistrement|रिकॉर्ड|记录|記録',
  'İşlem tamamlanamadı.':
      'Operation could not be completed.|Vorgang konnte nicht abgeschlossen werden.|Не удалось завершить операцию.|تعذّر إكمال العملية.|L’opération n’a pas pu être terminée.|कार्य पूरा नहीं हो सका।|操作未能完成。|処理を完了できませんでした。',
  'İşlem tamamlanamadı. Yeniden göndermeden önce durumu kontrol edin.':
      'Operation failed. Check its status before resubmitting.|Vorgang fehlgeschlagen. Vor erneutem Senden Status prüfen.|Операция не завершена. Проверьте статус перед повторной отправкой.|فشلت العملية. تحقّق من حالتها قبل إعادة الإرسال.|Échec. Vérifiez l’état avant de renvoyer.|कार्य विफल। दोबारा भेजने से पहले स्थिति जाँचें।|操作失败。重新提交前请检查状态。|処理に失敗しました。再送信する前に状態を確認してください。',
  'İşlem tamamlanamadı. Kurtar düğmesiyle kontrol et.':
      'Operation failed. Check using Recover.|Vorgang fehlgeschlagen. Mit Wiederherstellen prüfen.|Операция не завершена. Нажмите «Восстановить».|تعذّرت العملية. تحقّق باستخدام الاسترداد.|Échec. Vérifiez avec Récupérer.|कार्य विफल। पुनर्प्राप्ति बटन से जाँचें।|操作失败。请使用恢复按钮检查。|処理に失敗しました。「復元」で確認してください。',
  'İşlem tamamlanamadı. Bağlantını kontrol edip tekrar dene.':
      'Operation failed. Check your connection and try again.|Vorgang fehlgeschlagen. Verbindung prüfen und erneut versuchen.|Не удалось завершить операцию. Проверьте подключение и повторите.|فشلت العملية. تحقّق من الاتصال وحاول مجدداً.|Échec. Vérifiez la connexion et réessayez.|कार्य विफल। कनेक्शन जाँचकर फिर कोशिश करें।|操作失败。请检查连接后重试。|処理に失敗しました。接続を確認して再試行してください。',
  'İşlem tamamlanamadı. Dosyayı ve depolama alanını kontrol et.':
      'Operation failed. Check the file and storage space.|Vorgang fehlgeschlagen. Datei und Speicherplatz prüfen.|Ошибка операции. Проверьте файл и свободное место.|فشلت العملية. تحقّق من الملف ومساحة التخزين.|Échec. Vérifiez le fichier et l’espace disponible.|कार्य विफल। फ़ाइल और स्टोरेज जाँचें।|操作失败。请检查文件和存储空间。|処理に失敗しました。ファイルと空き容量を確認してください。',
  'Geçerli bir StyleMuse yedek dosyası seç.':
      'Choose a valid StyleMuse backup file.|Gültige StyleMuse-Sicherung auswählen.|Выберите корректную резервную копию StyleMuse.|اختر ملف نسخة احتياطية صالحاً لـ StyleMuse.|Choisissez une sauvegarde StyleMuse valide.|मान्य StyleMuse बैकअप फ़ाइल चुनें।|请选择有效的StyleMuse备份文件。|有効なStyleMuseバックアップを選択してください。',
  'Yedek dosyası 100 MB sınırını aşıyor.':
      'The backup exceeds the 100 MB limit.|Die Sicherung überschreitet 100 MB.|Размер копии превышает 100 МБ.|تتجاوز النسخة حد 100 ميغابايت.|La sauvegarde dépasse 100 Mo.|बैकअप 100 MB की सीमा से बड़ा है।|备份文件超过100MB限制。|バックアップは100MBの上限を超えています。',
  'Yedek hazır.':
      'Backup ready.|Sicherung bereit.|Копия готова.|النسخة الاحتياطية جاهزة.|Sauvegarde prête.|बैकअप तैयार है।|备份已就绪。|バックアップの準備ができました。',
  'İyileştir': 'Enhance|Verbessern|Улучшить|تحسين|Améliorer|सुधारें|优化|補正する',
  'AI sağlayıcısı sunucunun erişim bilgilerini reddetti.':
      'The AI provider rejected the server credentials.|Der KI-Anbieter hat die Server-Zugangsdaten abgelehnt.|Провайдер ИИ отклонил учётные данные сервера.|رفض مزود الذكاء الاصطناعي بيانات وصول الخادم.|Le fournisseur IA a rejeté les identifiants serveur.|एआई प्रदाता ने सर्वर की पहुँच जानकारी अस्वीकार की।|AI服务商拒绝了服务器凭据。|AIプロバイダーがサーバー認証情報を拒否しました。',
  'AI sağlayıcısının istek sınırına ulaşıldı.':
      'The AI provider request limit was reached.|Das Anfragelimit des KI-Anbieters wurde erreicht.|Достигнут лимит запросов провайдера ИИ.|تم بلوغ حد طلبات مزود الذكاء الاصطناعي.|Limite de requêtes du fournisseur IA atteinte.|एआई प्रदाता की अनुरोध सीमा पूरी हुई।|已达到AI服务商请求限制。|AIプロバイダーのリクエスト上限に達しました。',
  'Sağlayıcı kredisi yetersiz.':
      'Insufficient provider credit.|Anbieter-Guthaben unzureichend.|Недостаточно средств у провайдера.|رصيد مزود الخدمة غير كافٍ.|Crédit fournisseur insuffisant.|प्रदाता का क्रेडिट अपर्याप्त है।|服务商额度不足。|プロバイダーのクレジットが不足しています。',
  'Bağlantı kurulamadı. Lütfen tekrar dene.':
      'Could not connect. Please try again.|Keine Verbindung. Bitte erneut versuchen.|Не удалось подключиться. Повторите попытку.|تعذّر الاتصال. حاول مجدداً.|Connexion impossible. Réessayez.|कनेक्शन नहीं हुआ। फिर कोशिश करें।|无法连接。请重试。|接続できませんでした。再試行してください。',
  'Dolap açılamadı.':
      'Could not open wardrobe.|Kleiderschrank konnte nicht geöffnet werden.|Не удалось открыть гардероб.|تعذّر فتح الخزانة.|Impossible d’ouvrir le dressing.|अलमारी नहीं खुल सकी।|无法打开衣橱。|クローゼットを開けませんでした。',
  'Fotoğraf çok büyük.':
      'Photo is too large.|Foto ist zu groß.|Фото слишком большое.|الصورة كبيرة جداً.|La photo est trop volumineuse.|फ़ोटो बहुत बड़ी है।|照片过大。|写真が大きすぎます。',
  'Google ile giriş yap':
      'Sign in with Google|Mit Google anmelden|Войти через Google|تسجيل الدخول باستخدام Google|Se connecter avec Google|Google से साइन इन करें|使用Google登录|Googleでログイン',
  'Google girişi doğrulandı, profil yüklenemedi. Girişi tekrarlamadan önce profili yenile.':
      'Google sign-in was verified, but the profile could not load. Refresh the profile before signing in again.|Google-Anmeldung bestätigt, Profil konnte nicht geladen werden. Profil vor erneuter Anmeldung aktualisieren.|Вход Google подтверждён, но профиль не загрузился. Обновите профиль перед повторным входом.|تم التحقق من دخول Google، لكن تعذّر تحميل الملف الشخصي. حدّث الملف قبل تسجيل الدخول مجدداً.|Connexion Google vérifiée, mais profil non chargé. Actualisez le profil avant de vous reconnecter.|Google साइन-इन सत्यापित है, लेकिन प्रोफ़ाइल लोड नहीं हुई। फिर साइन इन करने से पहले प्रोफ़ाइल रीफ़्रेश करें।|Google登录已验证，但无法加载个人资料。再次登录前请刷新个人资料。|Googleログインは確認済みですが、プロフィールを読み込めませんでした。再ログインの前にプロフィールを更新してください。',
  'Google bağlantısı tamamlanamadı. Lütfen tekrar dene.':
      'Google connection failed. Please try again.|Google-Verbindung fehlgeschlagen. Erneut versuchen.|Не удалось подключиться к Google. Повторите.|تعذّر الاتصال بـ Google. حاول مجدداً.|Connexion Google impossible. Réessayez.|Google कनेक्शन विफल। फिर कोशिश करें।|Google连接失败。请重试。|Google接続に失敗しました。再試行してください。',
  'Google girişi henüz yapılandırılmadı.':
      'Google sign-in is not configured yet.|Google-Anmeldung noch nicht eingerichtet.|Вход Google ещё не настроен.|لم يُعدّ تسجيل الدخول بـ Google بعد.|Connexion Google non configurée.|Google साइन-इन अभी कॉन्फ़िगर नहीं है।|尚未配置Google登录。|Googleログインは未設定です。',
  'Sunucuda Android Google girişi henüz hazır değil.':
      'Android Google sign-in is not ready on the server.|Android-Google-Anmeldung auf dem Server nicht bereit.|Вход Google для Android на сервере ещё не готов.|تسجيل دخول Google لـ Android غير جاهز على الخادم.|La connexion Google Android n’est pas prête sur le serveur.|सर्वर पर Android Google साइन-इन तैयार नहीं है।|服务器上的Android Google登录尚未就绪。|サーバーのAndroid Googleログインは準備できていません。',
  'Google Android giriş yapılandırması hatalı. Uygulama imzası ve OAuth istemcisi kontrol edilmeli.':
      'Android Google sign-in is misconfigured. Check the app signature and OAuth client.|Android-Google-Anmeldung falsch konfiguriert. App-Signatur und OAuth-Client prüfen.|Ошибка настройки входа Google Android. Проверьте подпись и OAuth-клиент.|إعداد دخول Google لـ Android غير صحيح. تحقّق من توقيع التطبيق وعميل OAuth.|Connexion Google Android mal configurée. Vérifiez la signature et le client OAuth.|Android Google साइन-इन सेटिंग गलत है। ऐप हस्ताक्षर और OAuth क्लाइंट जाँचें।|Android Google登录配置错误。请检查应用签名和OAuth客户端。|Android Googleログイン設定に誤りがあります。アプリ署名とOAuthクライアントを確認してください。',
  'GÖRÜNÜM': 'APPEARANCE|DARSTELLUNG|ВНЕШНИЙ ВИД|المظهر|APPARENCE|रूप|外观|表示',
  'KİŞİSEL': 'PERSONAL|PERSÖNLICH|ЛИЧНОЕ|شخصي|PERSONNEL|व्यक्तिगत|个人|個人設定',
  'VERİLER': 'DATA|DATEN|ДАННЫЕ|البيانات|DONNÉES|डेटा|数据|データ',
  'Kıyafet silinsin mi?':
      'Delete garment?|Kleidungsstück löschen?|Удалить вещь?|حذف قطعة الملابس؟|Supprimer le vêtement ?|कपड़ा हटाएँ?|删除衣物？|服を削除しますか？',
  'Kıyafetlerini ayır, üzerinde dene,\nrahat kombinler oluştur.':
      'Extract your clothes, try them on,\ncreate effortless outfits.|Kleidung freistellen, anprobieren,\nentspannte Outfits erstellen.|Выделяйте одежду, примеряйте её,\nсоздавайте удобные образы.|افصل ملابسك وجرّبها،\nوأنشئ إطلالات مريحة.|Détourez vos vêtements, essayez-les,\ncréez des tenues facilement.|कपड़े अलग करें, पहनकर देखें,\nआरामदायक पहनावे बनाएँ।|提取衣物、虚拟试穿，\n轻松打造穿搭。|服を切り出して試着し、\n手軽にコーデを作りましょう。',
  'Tek fotoğraftan\nbirden fazla ürün çıkar':
      'Extract multiple items\nfrom one photo|Mehrere Artikel aus\neinem Foto freistellen|Выделите несколько вещей\nиз одного фото|استخرج عدة قطع\nمن صورة واحدة|Extrayez plusieurs articles\nd’une seule photo|एक फ़ोटो से\nकई आइटम अलग करें|从一张照片中\n提取多件物品|1枚の写真から\n複数のアイテムを切り出す',
  'Yapay zekâ ile kıyafetleri ayır':
      'Extract clothes with AI|Kleidung mit KI freistellen|Выделить одежду с ИИ|فصل الملابس بالذكاء الاصطناعي|Détourer les vêtements avec l’IA|एआई से कपड़े अलग करें|使用AI提取衣物|AIで服を切り出す',
  'İşlem kontrol ediliyor…':
      'Checking operation…|Vorgang wird geprüft…|Проверка операции…|جارٍ التحقق من العملية…|Vérification de l’opération…|कार्य जाँचा जा रहा है…|正在检查操作…|処理を確認中…',
  'İşlemin güvenle saklandı. Yeniden gönderilmez.':
      'Your operation is safely stored. It will not be resubmitted.|Vorgang sicher gespeichert. Er wird nicht erneut gesendet.|Операция сохранена. Повторной отправки не будет.|حُفظت العملية بأمان. لن تُرسل مجدداً.|Opération enregistrée. Elle ne sera pas renvoyée.|कार्य सुरक्षित है। दोबारा नहीं भेजा जाएगा।|操作已安全保存，不会重复提交。|処理は安全に保存されました。再送信されません。',
  'Fotoğraf hazır.':
      'Photo ready.|Foto bereit.|Фото готово.|الصورة جاهزة.|Photo prête.|फ़ोटो तैयार है।|照片已就绪。|写真の準備ができました。',
  'Kombin hazır.':
      'Outfit ready.|Outfit bereit.|Образ готов.|الإطلالة جاهزة.|Tenue prête.|पहनावा तैयार है।|穿搭已就绪。|コーデの準備ができました。',
  'Giydirme tamamlanamadı.':
      'Try-on could not be completed.|Anprobe konnte nicht abgeschlossen werden.|Не удалось завершить примерку.|تعذّر إكمال التجربة.|L’essayage n’a pas pu être terminé.|ट्राई-ऑन पूरा नहीं हो सका।|试穿未能完成。|試着を完了できませんでした。',
  'Giydirme oturumu bulunamadı veya süresi doldu.':
      'Try-on session not found or expired.|Anprobe-Sitzung fehlt oder ist abgelaufen.|Сессия примерки не найдена или истекла.|جلسة التجربة مفقودة أو منتهية.|Session d’essayage absente ou expirée.|ट्राई-ऑन सत्र नहीं मिला या समाप्त हो गया।|试穿会话不存在或已过期。|試着セッションが見つからないか期限切れです。',
  'Gönderim doğrulanamadı. Adım yeniden gönderilmez.':
      'Submission could not be verified. This step will not be resubmitted.|Senden nicht bestätigt. Schritt wird nicht erneut gesendet.|Отправка не подтверждена. Шаг не будет отправлен повторно.|تعذّر التحقق من الإرسال. لن تُعاد الخطوة.|Envoi non vérifié. Cette étape ne sera pas renvoyée.|भेजना सत्यापित नहीं हुआ। चरण दोबारा नहीं भेजा जाएगा।|无法确认提交。不会重复提交此步骤。|送信を確認できませんでした。このステップは再送信されません。',
  'KOMBİN\nÖNER':
      'SUGGEST\nOUTFIT|OUTFIT\nVORSCHLAGEN|ПОДОБРАТЬ\nОБРАЗ|اقترح\nإطلالة|PROPOSER\nUNE TENUE|पहनावा\nसुझाएँ|推荐\n穿搭|コーデを\n提案',
  'Yapay zekâ ile gerçekçi giydir':
      'Realistic AI try-on|Realistische KI-Anprobe|Реалистичная примерка с ИИ|تجربة واقعية بالذكاء الاصطناعي|Essayage IA réaliste|एआई से वास्तविक जैसा ट्राई-ऑन|AI逼真试穿|AIでリアルに試着',
  'Yarım kalan kombin · Seçimleri giydir ile devam et.':
      'Unfinished outfit · Continue with Try on selections.|Offenes Outfit · Mit Auswahl anprobieren fortsetzen.|Незавершённый образ · Продолжите примерку выбранного.|إطلالة غير مكتملة · تابع بتجربة المحدد.|Tenue inachevée · Continuez avec les sélections.|अधूरा पहनावा · चुने कपड़ों के ट्राई-ऑन से आगे बढ़ें।|未完成穿搭 · 使用试穿所选继续。|未完了コーデ · 選択した服の試着で続けてください。',
  'İşlem cihazda durduruldu. Kullanılan jetonlar geri yüklenmez; sonucu Kurtar ile kontrol et.':
      'Operation stopped on device. Used tokens are not refunded; check the result with Recover.|Vorgang auf Gerät gestoppt. Verwendete Token werden nicht erstattet; Ergebnis mit Wiederherstellen prüfen.|Операция остановлена на устройстве. Токены не возвращаются; проверьте результат через восстановление.|أُوقفت العملية على الجهاز. الرموز المستخدمة لا تُرد؛ تحقّق من النتيجة بالاسترداد.|Opération arrêtée sur l’appareil. Jetons non remboursés ; vérifiez avec Récupérer.|कार्य डिवाइस पर रोका गया। इस्तेमाल टोकन वापस नहीं होंगे; पुनर्प्राप्ति से नतीजा जाँचें।|操作已在设备上停止。已用点数不退还；请使用恢复检查结果。|端末上で処理を停止しました。使用済みトークンは戻りません。「復元」で結果を確認してください。',
  'İşlem kesildi. Kurtar ile durumu kontrol et.':
      'Operation interrupted. Check status with Recover.|Vorgang unterbrochen. Status mit Wiederherstellen prüfen.|Операция прервана. Проверьте статус через восстановление.|انقطعت العملية. تحقّق من الحالة بالاسترداد.|Opération interrompue. Vérifiez avec Récupérer.|कार्य बाधित हुआ। पुनर्प्राप्ति से स्थिति जाँचें।|操作中断。请使用恢复检查状态。|処理が中断しました。「復元」で状態を確認してください。',
  'İşlem tamamlanamadı. Google girişini ve bağlantını kontrol et.':
      'Operation failed. Check Google sign-in and your connection.|Vorgang fehlgeschlagen. Google-Anmeldung und Verbindung prüfen.|Операция не завершена. Проверьте вход Google и подключение.|فشلت العملية. تحقّق من دخول Google والاتصال.|Échec. Vérifiez la connexion Google et le réseau.|कार्य विफल। Google लॉगिन और कनेक्शन जाँचें।|操作失败。请检查Google登录和网络连接。|処理に失敗しました。Googleログインと接続を確認してください。',
};

String? nativeTranslation(String text, int languageIndex) {
  final row = nativePhrases[text];
  if (row == null || languageIndex < 1 || languageIndex > 8) return null;
  return row.split('|')[languageIndex - 1];
}
