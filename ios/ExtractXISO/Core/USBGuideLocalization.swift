import Foundation

/// Localized strings for the interactive 4-step iPhone-only Xbox 360 USB Setup Guide (all 25 languages + system auto-detect).
struct USBGuideL10n {
    let guideButtonTitle: String
    let guideNavTitle: String
    let stepCounterPrefix: String
    let nextButton: String
    let prevButton: String
    let closeButton: String

    let step1Title: String
    let step1Body: String
    let step1Tip: String

    let step2Title: String
    let step2Body: String
    let step2CreateButton: String
    let step2CreatedSuccess: String

    let step3Title: String
    let step3Body: String
    let step3Warning: String

    let step4Title: String
    let step4Body: String
    let step4SelectButton: String
}

func getUSBGuideStrings(for choice: String) -> USBGuideL10n {
    let code = resolveIOSLanguageCode(choice)
    switch code {
    case "it":
        return USBGuideL10n(
            guideButtonTitle: "Guida Setup USB (Senza PC)",
            guideNavTitle: "Guida USB Xbox 360",
            stepCounterPrefix: "Passo",
            nextButton: "Avanti",
            prevButton: "Indietro",
            closeButton: "Chiudi",
            step1Title: "1. Formatta la chiavetta su iPhone",
            step1Body: "Collega la chiavetta USB all'iPhone, apri l'app File di Apple, tieni premuto sulla chiavetta (es. NO NAME) → tocca \"Inizializza\" → scegli \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Nota: l'inizializzazione cancella i dati presenti sulla chiavetta. Serve solo la prima volta per rendere visibile la cartella Content su iPhone.",
            step2Title: "2. Crea Content / 0000000000000000",
            step2Body: "Tocca il pulsante qui sotto: l'app preparerà automaticamente la cartella \"Content\" con dentro \"0000000000000000\". Nella schermata che si apre, entra nella chiavetta USB e tocca \"Salva\".",
            step2CreateButton: "Crea cartella Content sulla USB",
            step2CreatedSuccess: "Cartella Content/0000000000000000 salvata con successo!",
            step3Title: "3. Copia i giochi sulla Xbox 360",
            step3Body: "Collega la chiavetta alla Xbox 360 e copia, installa o scarica i giochi e i DLC sulla chiavetta. La console li salverà dentro la cartella Content visibile.",
            step3Warning: "IMPORTANTE: NON formattare la chiavetta dalla Xbox 360! La console la riconoscerà automaticamente in FAT32.",
            step4Title: "4. Apri la cartella Content su iPhone",
            step4Body: "Ricollega la chiavetta all'iPhone, tocca il pulsante qui sotto, entra nella chiavetta USB, entra nella cartella \"Content\" e tocca \"Apri\". Potrai convertire i giochi in XISO o scaricare i DLC!",
            step4SelectButton: "Seleziona cartella Content"
        )
    case "es":
        return USBGuideL10n(
            guideButtonTitle: "Guía USB (Sin PC)",
            guideNavTitle: "Guía USB Xbox 360",
            stepCounterPrefix: "Paso",
            nextButton: "Siguiente",
            prevButton: "Atrás",
            closeButton: "Cerrar",
            step1Title: "1. Formatea el USB en iPhone",
            step1Body: "Conecta el USB al iPhone, abre la app Archivos de Apple, mantén pulsado el USB (p. ej. NO NAME) → toca \"Borrar\" → elige \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Nota: esto borra el USB y solo hace falta una vez para que la carpeta Content sea visible en iPhone.",
            step2Title: "2. Crear Content / 0000000000000000",
            step2Body: "Toca el botón de abajo: la app creará automáticamente \"Content/0000000000000000\". Entra en tu USB y toca \"Guardar\".",
            step2CreateButton: "Crear carpeta Content en USB",
            step2CreatedSuccess: "¡Carpeta Content/0000000000000000 guardada!",
            step3Title: "3. Copia juegos en Xbox 360",
            step3Body: "Conecta el USB a tu Xbox 360 y copia, instala o descarga juegos y DLC en la unidad. La consola los guardará dentro de Content.",
            step3Warning: "IMPORTANTE: ¡NO formatees el USB en la Xbox 360! Lo detectará automáticamente en FAT32.",
            step4Title: "4. Abre la carpeta Content en iPhone",
            step4Body: "Vuelve a conectar el USB al iPhone, toca el botón de abajo, abre el USB, entra en \"Content\" y toca \"Abrir\".",
            step4SelectButton: "Seleccionar carpeta Content"
        )
    case "fr":
        return USBGuideL10n(
            guideButtonTitle: "Guide USB (Sans PC)",
            guideNavTitle: "Guide USB Xbox 360",
            stepCounterPrefix: "Étape",
            nextButton: "Suivant",
            prevButton: "Retour",
            closeButton: "Fermer",
            step1Title: "1. Formater la clé USB sur iPhone",
            step1Body: "Branchez la clé USB sur l'iPhone, ouvrez l'app Fichiers d'Apple, maintenez le doigt sur la clé (ex. NO NAME) → touchez \"Effacer\" → choisissez \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Note : cela efface la clé une seule fois pour que le dossier Content reste visible sur iPhone.",
            step2Title: "2. Créer Content / 0000000000000000",
            step2Body: "Touchez le bouton ci-dessous : l'app crée automatiquement \"Content/0000000000000000\". Ouvrez votre clé USB et touchez \"Enregistrer\".",
            step2CreateButton: "Créer le dossier Content sur USB",
            step2CreatedSuccess: "Dossier Content/0000000000000000 enregistré !",
            step3Title: "3. Copier les jeux sur Xbox 360",
            step3Body: "Branchez la clé sur la Xbox 360 puis copiez, installez ou téléchargez vos jeux et DLC dessus.",
            step3Warning: "IMPORTANT : NE formatez PAS la clé sur la Xbox 360 ! Elle sera reconnue automatiquement en FAT32.",
            step4Title: "4. Ouvrir le dossier Content sur iPhone",
            step4Body: "Rebranchez la clé sur l'iPhone, touchez le bouton ci-dessous, ouvrez la clé USB, entrez dans \"Content\" puis touchez \"Ouvrir\".",
            step4SelectButton: "Sélectionner le dossier Content"
        )
    case "de":
        return USBGuideL10n(
            guideButtonTitle: "USB-Anleitung (Ohne PC)",
            guideNavTitle: "Xbox 360 USB-Anleitung",
            stepCounterPrefix: "Schritt",
            nextButton: "Weiter",
            prevButton: "Zurück",
            closeButton: "Schließen",
            step1Title: "1. USB-Stick am iPhone formatieren",
            step1Body: "Schließe den USB-Stick ans iPhone an, öffne die Apple Dateien-App, halte den Stick gedrückt (z. B. NO NAME) → tippe auf \"Löschen\" → wähle \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Hinweis: Dies löscht den Stick einmalig, damit der Ordner Content auf dem iPhone sichtbar bleibt.",
            step2Title: "2. Content / 0000000000000000 erstellen",
            step2Body: "Tippe unten auf den Button: Die App erstellt automatisch \"Content/0000000000000000\". Öffne deinen USB-Stick und tippe auf \"Sichern\".",
            step2CreateButton: "Content-Ordner auf USB erstellen",
            step2CreatedSuccess: "Ordner Content/0000000000000000 gespeichert!",
            step3Title: "3. Spiele auf der Xbox 360 kopieren",
            step3Body: "Stecke den USB-Stick in die Xbox 360 und kopiere, installiere oder lade Spiele und DLCs darauf.",
            step3Warning: "WICHTIG: Formatiere den USB-Stick NICHT auf der Xbox 360! FAT32 wird automatisch erkannt.",
            step4Title: "4. Content-Ordner am iPhone öffnen",
            step4Body: "Schließe den USB-Stick wieder ans iPhone an, tippe unten auf den Button, öffne den USB-Stick, gehe in \"Content\" und tippe auf \"Öffnen\".",
            step4SelectButton: "Content-Ordner auswählen"
        )
    case "pt":
        return USBGuideL10n(
            guideButtonTitle: "Guia USB (Sem PC)",
            guideNavTitle: "Guia USB Xbox 360",
            stepCounterPrefix: "Passo",
            nextButton: "Avançar",
            prevButton: "Voltar",
            closeButton: "Fechar",
            step1Title: "1. Formate o USB no iPhone",
            step1Body: "Conecte o pendrive ao iPhone, abra o app Arquivos da Apple, pressione e segure o pendrive (ex. NO NAME) → toque em \"Apagar\" → escolha \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Nota: isso apaga o pendrive uma única vez para manter a pasta Content visível no iPhone.",
            step2Title: "2. Criar Content / 0000000000000000",
            step2Body: "Toque no botão abaixo: o app cria automaticamente \"Content/0000000000000000\". Abra seu pendrive e toque em \"Salvar\".",
            step2CreateButton: "Criar pasta Content no USB",
            step2CreatedSuccess: "Pasta Content/0000000000000000 salva!",
            step3Title: "3. Copie os jogos no Xbox 360",
            step3Body: "Conecte o pendrive no Xbox 360 e copie, instale ou baixe seus jogos e DLCs nele.",
            step3Warning: "IMPORTANTE: NÃO formate o pendrive no Xbox 360! Ele reconhecerá FAT32 automaticamente.",
            step4Title: "4. Abra a pasta Content no iPhone",
            step4Body: "Reconecte o pendrive ao iPhone, toque no botão abaixo, entre no pendrive, abra \"Content\" e toque em \"Abrir\".",
            step4SelectButton: "Selecionar pasta Content"
        )
    case "ru":
        return USBGuideL10n(
            guideButtonTitle: "Гид по USB (Без ПК)",
            guideNavTitle: "Настройка USB Xbox 360",
            stepCounterPrefix: "Шаг",
            nextButton: "Далее",
            prevButton: "Назад",
            closeButton: "Закрыть",
            step1Title: "1. Отформатируйте USB на iPhone",
            step1Body: "Подключите флешку к iPhone, откройте приложение «Файлы», удерживайте флешку (NO NAME) → «Стереть» → выберите «MS-DOS (FAT)» (FAT32).",
            step1Tip: "Примечание: это нужно сделать один раз, чтобы папка Content была видна на iPhone.",
            step2Title: "2. Создайте Content / 0000000000000000",
            step2Body: "Нажмите кнопку ниже: приложение создаст «Content/0000000000000000». Откройте флешку и нажмите «Сохранить».",
            step2CreateButton: "Создать папку Content на USB",
            step2CreatedSuccess: "Папка Content/0000000000000000 сохранена!",
            step3Title: "3. Скопируйте игры на Xbox 360",
            step3Body: "Подключите флешку к Xbox 360 и скопируйте, установите или скачайте игры и DLC.",
            step3Warning: "ВАЖНО: НЕ форматируйте флешку на Xbox 360! Консоль сама распознает FAT32.",
            step4Title: "4. Откройте папку Content на iPhone",
            step4Body: "Снова подключите флешку к iPhone, нажмите кнопку ниже, откройте флешку, зайдите в «Content» и нажмите «Открыть».",
            step4SelectButton: "Выбрать папку Content"
        )
    case "ja":
        return USBGuideL10n(
            guideButtonTitle: "USB設定ガイド (PC不要)",
            guideNavTitle: "Xbox 360 USBガイド",
            stepCounterPrefix: "ステップ",
            nextButton: "次へ",
            prevButton: "戻る",
            closeButton: "閉じる",
            step1Title: "1. iPhoneでUSBをフォーマット",
            step1Body: "USBメモリをiPhoneに接続し、Appleの「ファイル」アプリでUSB（NO NAME等）を長押し →「消去」→「MS-DOS (FAT)」(FAT32) を選択します。",
            step1Tip: "注：iPhoneでContentフォルダを表示できるようにするため初回のみ必要です。",
            step2Title: "2. Content / 0000000000000000 を作成",
            step2Body: "下のボタンをタップするとアプリが「Content/0000000000000000」を自動作成します。USBメモリを開いて「保存」をタップしてください。",
            step2CreateButton: "USBにContentフォルダを作成",
            step2CreatedSuccess: "Content/0000000000000000 を保存しました！",
            step3Title: "3. Xbox 360でゲームをコピー",
            step3Body: "USBメモリをXbox 360に接続し、ゲームやDLCをコピー・インストール・ダウンロードします。",
            step3Warning: "重要：Xbox 360側でフォーマットしないでください！FAT32のまま自動認識されます。",
            step4Title: "4. iPhoneでContentフォルダを開く",
            step4Body: "USBを再びiPhoneに接続し、下のボタンをタップしてUSB内の「Content」フォルダを開き「開く」をタップします。",
            step4SelectButton: "Contentフォルダを選択"
        )
    case "zh-Hans":
        return USBGuideL10n(
            guideButtonTitle: "USB设置指南（无需电脑）",
            guideNavTitle: "Xbox 360 USB指南",
            stepCounterPrefix: "步骤",
            nextButton: "下一步",
            prevButton: "上一步",
            closeButton: "关闭",
            step1Title: "1. 在iPhone上格式化U盘",
            step1Body: "将U盘连接到iPhone，打开苹果「文件」App，长按U盘（如 NO NAME）→ 点按「抹掉」→ 选择「MS-DOS (FAT)」(FAT32)。",
            step1Tip: "提示：只需操作一次，即可让 Content 文件夹在 iPhone 上可见。",
            step2Title: "2. 创建 Content / 0000000000000000",
            step2Body: "点按下方按钮，App会自动生成「Content/0000000000000000」。进入U盘根目录后点按「存储」。",
            step2CreateButton: "在U盘创建 Content 文件夹",
            step2CreatedSuccess: "已保存 Content/0000000000000000！",
            step3Title: "3. 在Xbox 360上复制游戏",
            step3Body: "将U盘插入Xbox 360，把游戏和DLC复制、安装或下载到U盘中。",
            step3Warning: "重要：切勿在Xbox 360上格式化U盘！主机会自动识别FAT32。",
            step4Title: "4. 在iPhone上打开 Content 文件夹",
            step4Body: "将U盘重新接回iPhone，点按下方按钮，进入U盘并打开「Content」文件夹，然后点按「打开」。",
            step4SelectButton: "选择 Content 文件夹"
        )
    case "zh-Hant":
        return USBGuideL10n(
            guideButtonTitle: "USB設定指南（免電腦）",
            guideNavTitle: "Xbox 360 USB指南",
            stepCounterPrefix: "步驟",
            nextButton: "下一步",
            prevButton: "上一步",
            closeButton: "關閉",
            step1Title: "1. 在iPhone上格式化隨身碟",
            step1Body: "將隨身碟接上iPhone，打開Apple「檔案」App，長按隨身碟（如 NO NAME）→ 點一下「清除」→ 選擇「MS-DOS (FAT)」(FAT32)。",
            step1Tip: "提示：只需執行一次即可讓 Content 資料夾在 iPhone 上顯示。",
            step2Title: "2. 建立 Content / 0000000000000000",
            step2Body: "點一下下方按鈕，App會自動建立「Content/0000000000000000」。進入隨身碟後點一下「儲存」。",
            step2CreateButton: "在USB建立 Content 資料夾",
            step2CreatedSuccess: "已儲存 Content/0000000000000000！",
            step3Title: "3. 在Xbox 360上複製遊戲",
            step3Body: "將隨身碟插入Xbox 360，複製、安裝或下載遊戲與DLC至隨身碟。",
            step3Warning: "重要：切勿在Xbox 360上格式化隨身碟！主機會自動辨識FAT32。",
            step4Title: "4. 在iPhone開啟 Content 資料夾",
            step4Body: "將隨身碟接回iPhone，點一下下方按鈕，進入隨身碟並打開「Content」資料夾後點「打開」。",
            step4SelectButton: "選擇 Content 資料夾"
        )
    case "ko":
        return USBGuideL10n(
            guideButtonTitle: "USB 설정 가이드 (PC 불필요)",
            guideNavTitle: "Xbox 360 USB 가이드",
            stepCounterPrefix: "단계",
            nextButton: "다음",
            prevButton: "이전",
            closeButton: "닫기",
            step1Title: "1. iPhone에서 USB 포맷",
            step1Body: "USB를 iPhone에 연결하고 Apple '파일' 앱에서 USB(예: NO NAME)를 길게 누른 뒤 '지우기' → 'MS-DOS (FAT)'(FAT32)를 선택하세요.",
            step1Tip: "참고: iPhone에서 Content 폴더가 보이도록 처음 한 번만 필요합니다.",
            step2Title: "2. Content / 0000000000000000 생성",
            step2Body: "아래 버튼을 누르면 앱이 자동으로 'Content/0000000000000000'을 준비합니다. USB 드라이브로 들어가 '저장'을 누르세요.",
            step2CreateButton: "USB에 Content 폴더 만들기",
            step2CreatedSuccess: "Content/0000000000000000 저장 완료!",
            step3Title: "3. Xbox 360에서 게임 복사",
            step3Body: "USB를 Xbox 360에 연결하고 게임과 DLC를 복사, 설치 또는 다운로드하세요.",
            step3Warning: "중요: Xbox 360에서 USB를 포맷하지 마세요! FAT32를 자동으로 인식합니다.",
            step4Title: "4. iPhone에서 Content 폴더 열기",
            step4Body: "USB를 다시 iPhone에 연결하고 아래 버튼을 눌러 USB 안의 'Content' 폴더로 들어간 뒤 '열기'를 누르세요.",
            step4SelectButton: "Content 폴더 선택"
        )
    case "ar":
        return USBGuideL10n(
            guideButtonTitle: "دليل إعداد USB (بدون كمبيوتر)",
            guideNavTitle: "دليل USB لجهاز Xbox 360",
            stepCounterPrefix: "خطوة",
            nextButton: "التالي",
            prevButton: "السابق",
            closeButton: "إغلاق",
            step1Title: "1. تهيئة USB على iPhone",
            step1Body: "وصّل ذاكرة USB بالآيفون، افتح تطبيق «الملفات»، اضغط مطولاً على الذاكرة (مثل NO NAME) ← «مسح» ← اختر «MS-DOS (FAT)» (FAT32).",
            step1Tip: "ملاحظة: يتم هذا مرة واحدة فقط لإظهار مجلد Content على iPhone.",
            step2Title: "2. إنشاء Content / 0000000000000000",
            step2Body: "اضغط الزر أدناه لإنشاء مجلد Content وبداخله 0000000000000000 تلقائياً، ثم ادخل إلى ذاكرة USB واضغط «حفظ».",
            step2CreateButton: "إنشاء مجلد Content على USB",
            step2CreatedSuccess: "تم حفظ Content/0000000000000000 بنجاح!",
            step3Title: "3. نسخ الألعاب على Xbox 360",
            step3Body: "وصّل ذاكرة USB بجهاز Xbox 360 وانسخ أو ثبّت الألعاب والإضافات (DLC) عليها.",
            step3Warning: "مهم: لا تقم بتهيئة الذاكرة من Xbox 360! سيتعرف عليها تلقائياً بنظام FAT32.",
            step4Title: "4. فتح مجلد Content على iPhone",
            step4Body: "أعد توصيل USB بالآيفون، اضغط الزر أدناه، افتح ذاكرة USB ثم ادخل إلى مجلد Content واضغط «فتح».",
            step4SelectButton: "اختيار مجلد Content"
        )
    case "hi":
        return USBGuideL10n(
            guideButtonTitle: "USB सेटअप गाइड (बिना PC)",
            guideNavTitle: "Xbox 360 USB गाइड",
            stepCounterPrefix: "चरण",
            nextButton: "आगे",
            prevButton: "पीछे",
            closeButton: "बंद करें",
            step1Title: "1. iPhone पर USB फ़ॉर्मेट करें",
            step1Body: "USB को iPhone से जोड़ें, Apple Files ऐप खोलें, USB (NO NAME) को दबाए रखें → \"Erase\" → \"MS-DOS (FAT)\" (FAT32) चुनें।",
            step1Tip: "नोट: iPhone पर Content फ़ोल्डर दिखाने के लिए यह केवल पहली बार ज़रूरी है।",
            step2Title: "2. Content / 0000000000000000 बनाएँ",
            step2Body: "नीचे बटन टैप करें: ऐप अपने आप \"Content/0000000000000000\" तैयार करेगा। USB खोलकर \"Save\" टैप करें।",
            step2CreateButton: "USB पर Content फ़ोल्डर बनाएँ",
            step2CreatedSuccess: "Content/0000000000000000 सेव हो गया!",
            step3Title: "3. Xbox 360 पर गेम कॉपी करें",
            step3Body: "USB को Xbox 360 में लगाएँ और गेम व DLC कॉपी या डाउनलोड करें।",
            step3Warning: "महत्वपूर्ण: Xbox 360 पर USB को फ़ॉर्मेट न करें! कंसोल FAT32 को अपने आप पढ़ लेगा।",
            step4Title: "4. iPhone पर Content फ़ोल्डर खोलें",
            step4Body: "USB को वापस iPhone से जोड़ें, नीचे टैप करें, USB में \"Content\" खोलें और \"Open\" दबाएँ।",
            step4SelectButton: "Content फ़ोल्डर चुनें"
        )
    case "tr":
        return USBGuideL10n(
            guideButtonTitle: "USB Kurulum Rehberi (PC'siz)",
            guideNavTitle: "Xbox 360 USB Rehberi",
            stepCounterPrefix: "Adım",
            nextButton: "İleri",
            prevButton: "Geri",
            closeButton: "Kapat",
            step1Title: "1. USB'yi iPhone'da Biçimlendir",
            step1Body: "USB belleği iPhone'a takın, Apple Dosyalar uygulamasını açın, USB'ye (örn. NO NAME) basılı tutun → \"Sil\" → \"MS-DOS (FAT)\" (FAT32) seçin.",
            step1Tip: "Not: Content klasörünün iPhone'da görünmesi için yalnızca ilk seferde gerekir.",
            step2Title: "2. Content / 0000000000000000 Oluştur",
            step2Body: "Aşağıdaki düğmeye dokunun: uygulama otomatik olarak \"Content/0000000000000000\" klasörünü hazırlar. USB belleğin içine girip \"Kaydet\"e dokunun.",
            step2CreateButton: "USB'de Content Klasörü Oluştur",
            step2CreatedSuccess: "Content/0000000000000000 kaydedildi!",
            step3Title: "3. Oyunları Xbox 360'a Kopyala",
            step3Body: "USB'yi Xbox 360'a takın ve oyunlar ile DLC'leri USB'ye kopyalayın veya indirin.",
            step3Warning: "ÖNEMLİ: USB'yi Xbox 360'ta BİÇİMLENDİRMEYİN! Konsol FAT32'yi otomatik tanır.",
            step4Title: "4. iPhone'da Content Klasörünü Aç",
            step4Body: "USB'yi tekrar iPhone'a takın, aşağıdaki düğmeye dokunun, USB içindeki \"Content\" klasörüne girip \"Aç\"a dokunun.",
            step4SelectButton: "Content Klasörünü Seç"
        )
    case "nl":
        return USBGuideL10n(
            guideButtonTitle: "USB-handleiding (Zonder PC)",
            guideNavTitle: "Xbox 360 USB-handleiding",
            stepCounterPrefix: "Stap",
            nextButton: "Volgende",
            prevButton: "Vorige",
            closeButton: "Sluiten",
            step1Title: "1. Formatteer USB op iPhone",
            step1Body: "Sluit de USB-stick aan op je iPhone, open de Apple Bestanden-app, houd de USB-stick ingedrukt (bijv. NO NAME) → \"Wis\" → kies \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Opmerking: dit is maar één keer nodig zodat de map Content zichtbaar blijft op iPhone.",
            step2Title: "2. Maak Content / 0000000000000000",
            step2Body: "Tik hieronder: de app maakt automatisch \"Content/0000000000000000\". Open je USB-stick en tik op \"Bewaar\".",
            step2CreateButton: "Maak Content-map op USB",
            step2CreatedSuccess: "Map Content/0000000000000000 opgeslagen!",
            step3Title: "3. Kopieer games op Xbox 360",
            step3Body: "Sluit de USB-stick aan op de Xbox 360 en kopieer, installeer of download games en DLC's.",
            step3Warning: "BELANGRIJK: Formatteer de USB-stick NIET op de Xbox 360! FAT32 wordt automatisch herkend.",
            step4Title: "4. Open de map Content op iPhone",
            step4Body: "Sluit de USB-stick weer aan op je iPhone, tik hieronder, open de USB-stick, ga naar \"Content\" en tik op \"Open\".",
            step4SelectButton: "Selecteer map Content"
        )
    case "pl":
        return USBGuideL10n(
            guideButtonTitle: "Poradnik USB (Bez PC)",
            guideNavTitle: "Poradnik USB Xbox 360",
            stepCounterPrefix: "Krok",
            nextButton: "Dalej",
            prevButton: "Wstecz",
            closeButton: "Zamknij",
            step1Title: "1. Sformatuj USB na iPhonie",
            step1Body: "Podłącz pendrive do iPhone'a, otwórz aplikację Pliki Apple, przytrzymaj pendrive (np. NO NAME) → \"Wymaż\" → wybierz \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Uwaga: wystarczy zrobić to raz, aby folder Content był widoczny na iPhonie.",
            step2Title: "2. Utwórz Content / 0000000000000000",
            step2Body: "Dotknij przycisku poniżej: aplikacja utworzy \"Content/0000000000000000\". Wejdź na pendrive i dotknij \"Zachowaj\".",
            step2CreateButton: "Utwórz folder Content na USB",
            step2CreatedSuccess: "Zapisano Content/0000000000000000!",
            step3Title: "3. Skopiuj gry na Xbox 360",
            step3Body: "Podłącz pendrive do Xbox 360 i skopiuj, zainstaluj lub pobierz gry oraz DLC.",
            step3Warning: "WAŻNE: NIE formatuj pendrive'a na Xbox 360! Konsola sama rozpozna FAT32.",
            step4Title: "4. Otwórz folder Content na iPhonie",
            step4Body: "Podłącz pendrive ponownie do iPhone'a, dotknij przycisku poniżej, wejdź w \"Content\" i dotknij \"Otwórz\".",
            step4SelectButton: "Wybierz folder Content"
        )
    case "sv":
        return USBGuideL10n(
            guideButtonTitle: "USB-guide (Utan dator)",
            guideNavTitle: "Xbox 360 USB-guide",
            stepCounterPrefix: "Steg",
            nextButton: "Nästa",
            prevButton: "Tillbaka",
            closeButton: "Stäng",
            step1Title: "1. Formatera USB på iPhone",
            step1Body: "Anslut USB-minnet till iPhone, öppna Apple Filer, håll ned på USB-minnet (t.ex. NO NAME) → \"Radera\" → välj \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Obs: behövs bara första gången så att mappen Content syns på iPhone.",
            step2Title: "2. Skapa Content / 0000000000000000",
            step2Body: "Tryck nedan så skapar appen automatiskt \"Content/0000000000000000\". Öppna ditt USB-minne och tryck på \"Spara\".",
            step2CreateButton: "Skapa Content-mapp på USB",
            step2CreatedSuccess: "Content/0000000000000000 sparad!",
            step3Title: "3. Kopiera spel på Xbox 360",
            step3Body: "Anslut USB-minnet till Xbox 360 och kopiera, installera eller ladda ner spel och DLC.",
            step3Warning: "VIKTIGT: Formatera INTE USB-minnet på Xbox 360! FAT32 känns igen automatiskt.",
            step4Title: "4. Öppna Content på iPhone",
            step4Body: "Anslut USB-minnet till iPhone igen, tryck nedan, öppna \"Content\" på USB-minnet och tryck på \"Öppna\".",
            step4SelectButton: "Välj mappen Content"
        )
    case "uk":
        return USBGuideL10n(
            guideButtonTitle: "Гід USB (Без ПК)",
            guideNavTitle: "Налаштування USB Xbox 360",
            stepCounterPrefix: "Крок",
            nextButton: "Далі",
            prevButton: "Назад",
            closeButton: "Закрити",
            step1Title: "1. Відформатуйте USB на iPhone",
            step1Body: "Підключіть флешку до iPhone, відкрийте «Файли» Apple, утримуйте флешку (NO NAME) → «Стерти» → виберіть «MS-DOS (FAT)» (FAT32).",
            step1Tip: "Примітка: це потрібно лише один раз, щоб папка Content була видимою на iPhone.",
            step2Title: "2. Створіть Content / 0000000000000000",
            step2Body: "Натисніть кнопку нижче: додаток створить «Content/0000000000000000». Відкрийте флешку і натисніть «Зберегти».",
            step2CreateButton: "Створити папку Content на USB",
            step2CreatedSuccess: "Папку Content/0000000000000000 збережено!",
            step3Title: "3. Скопіюйте ігри на Xbox 360",
            step3Body: "Підключіть флешку до Xbox 360 і скопіюйте або завантажте ігри та DLC.",
            step3Warning: "ВАЖЛИВО: НЕ форматуйте флешку на Xbox 360! Консоль автоматично розпізнає FAT32.",
            step4Title: "4. Відкрийте папку Content на iPhone",
            step4Body: "Знову підключіть флешку до iPhone, натисніть кнопку нижче, зайдіть у «Content» і натисніть «Відкрити».",
            step4SelectButton: "Вибрати папку Content"
        )
    case "vi":
        return USBGuideL10n(
            guideButtonTitle: "Hướng dẫn USB (Không cần PC)",
            guideNavTitle: "Hướng dẫn USB Xbox 360",
            stepCounterPrefix: "Bước",
            nextButton: "Tiếp",
            prevButton: "Quay lại",
            closeButton: "Đóng",
            step1Title: "1. Định dạng USB trên iPhone",
            step1Body: "Cắm USB vào iPhone, mở ứng dụng Tệp của Apple, nhấn giữ USB (VD: NO NAME) → \"Xóa\" → chọn \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Lưu ý: chỉ cần làm một lần để thư mục Content hiển thị trên iPhone.",
            step2Title: "2. Tạo Content / 0000000000000000",
            step2Body: "Nhấn nút bên dưới để ứng dụng tự tạo \"Content/0000000000000000\". Vào USB rồi nhấn \"Lưu\".",
            step2CreateButton: "Tạo thư mục Content trên USB",
            step2CreatedSuccess: "Đã lưu Content/0000000000000000!",
            step3Title: "3. Chép game trên Xbox 360",
            step3Body: "Cắm USB vào Xbox 360 và chép, cài đặt hoặc tải game & DLC vào USB.",
            step3Warning: "QUAN TRỌNG: KHÔNG định dạng USB trên Xbox 360! Máy sẽ tự nhận FAT32.",
            step4Title: "4. Mở thư mục Content trên iPhone",
            step4Body: "Cắm lại USB vào iPhone, nhấn nút bên dưới, mở USB → vào thư mục \"Content\" và nhấn \"Mở\".",
            step4SelectButton: "Chọn thư mục Content"
        )
    case "th":
        return USBGuideL10n(
            guideButtonTitle: "คู่มือ USB (ไม่ต้องใช้ PC)",
            guideNavTitle: "คู่มือ USB Xbox 360",
            stepCounterPrefix: "ขั้นตอน",
            nextButton: "ถัดไป",
            prevButton: "ย้อนกลับ",
            closeButton: "ปิด",
            step1Title: "1. ฟอร์แมต USB บน iPhone",
            step1Body: "เสียบ USB เข้ากับ iPhone เปิดแอปไฟล์ของ Apple แตะค้างที่ USB (เช่น NO NAME) → \"ลบ\" → เลือก \"MS-DOS (FAT)\" (FAT32)",
            step1Tip: "หมายเหตุ: ทำเพียงครั้งแรกเพื่อให้โฟลเดอร์ Content มองเห็นได้บน iPhone",
            step2Title: "2. สร้าง Content / 0000000000000000",
            step2Body: "แตะปุ่มด้านล่าง แอปจะสร้าง \"Content/0000000000000000\" ให้อัตโนมัติ เข้าไปใน USB แล้วแตะ \"บันทึก\"",
            step2CreateButton: "สร้างโฟลเดอร์ Content บน USB",
            step2CreatedSuccess: "บันทึก Content/0000000000000000 สำเร็จ!",
            step3Title: "3. คัดลอกเกมบน Xbox 360",
            step3Body: "เสียบ USB เข้ากับ Xbox 360 แล้วคัดลอก ติดตั้ง หรือดาวน์โหลดเกมและ DLC ลงใน USB",
            step3Warning: "สำคัญ: อย่าฟอร์แมต USB บน Xbox 360! เครื่องจะอ่าน FAT32 โดยอัตโนมัติ",
            step4Title: "4. เปิดโฟลเดอร์ Content บน iPhone",
            step4Body: "เสียบ USB กลับเข้า iPhone แตะปุ่มด้านล่าง เปิดโฟลเดอร์ \"Content\" ใน USB แล้วแตะ \"เปิด\"",
            step4SelectButton: "เลือกโฟลเดอร์ Content"
        )
    case "id":
        return USBGuideL10n(
            guideButtonTitle: "Panduan USB (Tanpa PC)",
            guideNavTitle: "Panduan USB Xbox 360",
            stepCounterPrefix: "Langkah",
            nextButton: "Lanjut",
            prevButton: "Kembali",
            closeButton: "Tutup",
            step1Title: "1. Format USB di iPhone",
            step1Body: "Sambungkan USB ke iPhone, buka aplikasi File Apple, tekan lama USB (mis. NO NAME) → \"Hapus\" → pilih \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Catatan: hanya perlu sekali agar folder Content terlihat di iPhone.",
            step2Title: "2. Buat Content / 0000000000000000",
            step2Body: "Ketuk tombol di bawah: aplikasi otomatis menyiapkan \"Content/0000000000000000\". Masuk ke USB lalu ketuk \"Simpan\".",
            step2CreateButton: "Buat Folder Content di USB",
            step2CreatedSuccess: "Content/0000000000000000 berhasil disimpan!",
            step3Title: "3. Salin Game di Xbox 360",
            step3Body: "Colokkan USB ke Xbox 360 lalu salin, pasang, atau unduh game dan DLC ke USB.",
            step3Warning: "PENTING: JANGAN format USB di Xbox 360! Konsol akan mengenali FAT32 secara otomatis.",
            step4Title: "4. Buka Folder Content di iPhone",
            step4Body: "Sambungkan kembali USB ke iPhone, ketuk tombol di bawah, buka folder \"Content\" di USB lalu ketuk \"Buka\".",
            step4SelectButton: "Pilih Folder Content"
        )
    case "cs":
        return USBGuideL10n(
            guideButtonTitle: "Průvodce USB (Bez PC)",
            guideNavTitle: "Průvodce USB Xbox 360",
            stepCounterPrefix: "Krok",
            nextButton: "Další",
            prevButton: "Zpět",
            closeButton: "Zavřít",
            step1Title: "1. Naformátujte USB na iPhonu",
            step1Body: "Připojte USB k iPhonu, otevřete aplikaci Soubory od Apple, podržte prst na USB (např. NO NAME) → \"Smazat\" → vyberte \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Poznámka: stačí provést jednou, aby byla složka Content na iPhonu viditelná.",
            step2Title: "2. Vytvořte Content / 0000000000000000",
            step2Body: "Klepněte níže: aplikace automaticky vytvoří \"Content/0000000000000000\". Otevřete USB a klepněte na \"Uložit\".",
            step2CreateButton: "Vytvořit složku Content na USB",
            step2CreatedSuccess: "Složka Content/0000000000000000 uložena!",
            step3Title: "3. Zkopírujte hry na Xbox 360",
            step3Body: "Připojte USB k Xbox 360 a zkopírujte, nainstalujte nebo stáhněte hry a DLC.",
            step3Warning: "DŮLEŽITÉ: NEFORMÁTUJTE USB na Xbox 360! Konzole FAT32 rozpozná automaticky.",
            step4Title: "4. Otevřete složku Content na iPhonu",
            step4Body: "Znovu připojte USB k iPhonu, klepněte níže, otevřete složku \"Content\" na USB a klepněte na \"Otevřít\".",
            step4SelectButton: "Vybrat složku Content"
        )
    case "el":
        return USBGuideL10n(
            guideButtonTitle: "Οδηγός USB (Χωρίς PC)",
            guideNavTitle: "Οδηγός USB Xbox 360",
            stepCounterPrefix: "Βήμα",
            nextButton: "Επόμενο",
            prevButton: "Πίσω",
            closeButton: "Κλείσιμο",
            step1Title: "1. Διαμόρφωση USB στο iPhone",
            step1Body: "Συνδέστε το USB στο iPhone, ανοίξτε την εφαρμογή Αρχεία της Apple, πατήστε παρατεταμένα το USB (π.χ. NO NAME) → «Σβήσιμο» → επιλέξτε «MS-DOS (FAT)» (FAT32).",
            step1Tip: "Σημείωση: χρειάζεται μόνο μία φορά ώστε ο φάκελος Content να είναι ορατός στο iPhone.",
            step2Title: "2. Δημιουργία Content / 0000000000000000",
            step2Body: "Πατήστε παρακάτω: η εφαρμογή δημιουργεί αυτόματα το «Content/0000000000000000». Μπείτε στο USB και πατήστε «Αποθήκευση».",
            step2CreateButton: "Δημιουργία φακέλου Content στο USB",
            step2CreatedSuccess: "Ο φάκελος Content/0000000000000000 αποθηκεύτηκε!",
            step3Title: "3. Αντιγραφή παιχνιδιών στο Xbox 360",
            step3Body: "Συνδέστε το USB στο Xbox 360 και αντιγράψτε, εγκαταστήστε ή κατεβάστε παιχνίδια και DLC.",
            step3Warning: "ΣΗΜΑΝΤΙΚΟ: ΜΗΝ κάνετε διαμόρφωση του USB στο Xbox 360! Το FAT32 αναγνωρίζεται αυτόματα.",
            step4Title: "4. Άνοιγμα φακέλου Content στο iPhone",
            step4Body: "Συνδέστε ξανά το USB στο iPhone, πατήστε παρακάτω, ανοίξτε το «Content» μέσα στο USB και πατήστε «Άνοιγμα».",
            step4SelectButton: "Επιλογή φακέλου Content"
        )
    case "ro":
        return USBGuideL10n(
            guideButtonTitle: "Ghid USB (Fără PC)",
            guideNavTitle: "Ghid USB Xbox 360",
            stepCounterPrefix: "Pasul",
            nextButton: "Înainte",
            prevButton: "Înapoi",
            closeButton: "Închide",
            step1Title: "1. Formatează USB-ul pe iPhone",
            step1Body: "Conectează stick-ul USB la iPhone, deschide aplicația Fișiere Apple, ține apăsat pe USB (ex. NO NAME) → \"Șterge\" → alege \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Notă: este necesar o singură dată pentru ca folderul Content să fie vizibil pe iPhone.",
            step2Title: "2. Creează Content / 0000000000000000",
            step2Body: "Apasă butonul de mai jos: aplicația pregătește automat \"Content/0000000000000000\". Intră pe USB și apasă \"Salvează\".",
            step2CreateButton: "Creează folderul Content pe USB",
            step2CreatedSuccess: "Folderul Content/0000000000000000 a fost salvat!",
            step3Title: "3. Copiază jocurile pe Xbox 360",
            step3Body: "Conectează USB-ul la Xbox 360 și copiază, instalează sau descarcă jocurile și DLC-urile.",
            step3Warning: "IMPORTANT: NU formata USB-ul pe Xbox 360! Consola recunoaște automat FAT32.",
            step4Title: "4. Deschide folderul Content pe iPhone",
            step4Body: "Reconectează USB-ul la iPhone, apasă mai jos, intră în \"Content\" de pe USB și apasă \"Deschide\".",
            step4SelectButton: "Selectează folderul Content"
        )
    case "hu":
        return USBGuideL10n(
            guideButtonTitle: "USB útmutató (PC nélkül)",
            guideNavTitle: "Xbox 360 USB útmutató",
            stepCounterPrefix: "Lépés",
            nextButton: "Tovább",
            prevButton: "Vissza",
            closeButton: "Bezárás",
            step1Title: "1. USB formázása iPhone-on",
            step1Body: "Csatlakoztasd az USB-t az iPhone-hoz, nyisd meg az Apple Fájlok appot, tartsd nyomva az USB-t (pl. NO NAME) → \"Törlés\" → válaszd az \"MS-DOS (FAT)\" (FAT32) formátumot.",
            step1Tip: "Megjegyzés: csak egyszer kell megtenni, hogy a Content mappa látható maradjon iPhone-on.",
            step2Title: "2. Content / 0000000000000000 létrehozása",
            step2Body: "Koppints az alábbi gombra: az app automatikusan elkészíti a \"Content/0000000000000000\" mappát. Lépj be az USB-be és koppints a \"Mentés\" gombra.",
            step2CreateButton: "Content mappa létrehozása USB-n",
            step2CreatedSuccess: "Content/0000000000000000 elmentve!",
            step3Title: "3. Játékok másolása Xbox 360-on",
            step3Body: "Csatlakoztasd az USB-t az Xbox 360-hoz, és másold, telepítsd vagy töltsd le rá a játékokat és DLC-ket.",
            step3Warning: "FONTOS: NE formázd az USB-t az Xbox 360-on! A konzol automatikusan felismeri a FAT32-t.",
            step4Title: "4. Content mappa megnyitása iPhone-on",
            step4Body: "Csatlakoztasd vissza az USB-t az iPhone-hoz, koppints alább, nyisd meg az USB-n a \"Content\" mappát, majd koppints a \"Megnyitás\" gombra.",
            step4SelectButton: "Content mappa kiválasztása"
        )
    default: // English
        return USBGuideL10n(
            guideButtonTitle: "USB Setup Guide (No PC)",
            guideNavTitle: "Xbox 360 USB Guide",
            stepCounterPrefix: "Step",
            nextButton: "Next",
            prevButton: "Back",
            closeButton: "Close",
            step1Title: "1. Format USB Drive on iPhone",
            step1Body: "Connect the USB drive to your iPhone, open Apple's Files app, long-press the USB drive (e.g. NO NAME) → tap \"Erase\" → select \"MS-DOS (FAT)\" (FAT32).",
            step1Tip: "Note: Erasing is only needed once so the Content folder stays visible on iPhone without a PC.",
            step2Title: "2. Create Content / 0000000000000000",
            step2Body: "Tap the button below: the app will automatically prepare \"Content\" with \"0000000000000000\" inside. Open your USB drive and tap \"Save\".",
            step2CreateButton: "Create Content Folder on USB",
            step2CreatedSuccess: "Content/0000000000000000 saved successfully!",
            step3Title: "3. Copy Games on Xbox 360",
            step3Body: "Plug the USB drive into your Xbox 360 and copy, install, or download your games and DLCs to it. The console will save them inside the visible Content folder.",
            step3Warning: "IMPORTANT: Do NOT format the USB drive on the Xbox 360! The console automatically uses FAT32.",
            step4Title: "4. Open Content Folder on iPhone",
            step4Body: "Reconnect the USB drive to your iPhone, tap the button below, open your USB drive, enter the \"Content\" folder, and tap \"Open\". You can then convert games to XISO or download DLCs!",
            step4SelectButton: "Select Content Folder"
        )
    }
}

/// Localized strings for Tab 2 direct local folder browser (On My iPhone -> Extract-XISO) and .ZIP folder import across all 25 languages.
struct USBImportL10n {
    let importZipButton: String
    let localFoldersTitle: String
    let localFoldersEmptyHint: String
    let openInFilesButton: String
    let refreshButton: String
    let directFolderButton: String
    let extractingZipTitle: String
    let step4AltHint: String
}

func getUSBImportStrings(for choice: String) -> USBImportL10n {
    let code = resolveIOSLanguageCode(choice)
    switch code {
    case "it":
        return USBImportL10n(
            importZipButton: "Importa cartella .ZIP",
            localFoldersTitle: "Cartelle in Extract-XISO (Sul mio iPhone)",
            localFoldersEmptyHint: "Metodo 1 (più veloce): nell'app File di Apple copia la cartella «Content» dalla chiavetta USB dentro «Sul mio iPhone → Extract-XISO», poi tocca Aggiorna qui sopra.\n\nMetodo 2 (.ZIP): nell'app File tieni premuto sulla cartella «Content» (o su un singolo gioco) → «Comprimi», poi tocca «Importa cartella .ZIP».",
            openInFilesButton: "Apri in File",
            refreshButton: "Aggiorna",
            directFolderButton: "Selettore cartella USB",
            extractingZipTitle: "Estrazione archivio .ZIP in corso...",
            step4AltHint: "Se il pulsante \"Apri\" su iOS/Feather non seleziona le cartelle: copia «Content» in «Sul mio iPhone → Extract-XISO» con l'app File (apparirà subito qui dentro!), oppure comprimi la cartella in .ZIP e usa «Importa cartella .ZIP»."
        )
    case "es":
        return USBImportL10n(
            importZipButton: "Importar carpeta .ZIP",
            localFoldersTitle: "Carpetas en Extract-XISO (En mi iPhone)",
            localFoldersEmptyHint: "Método 1 (más rápido): en la app Archivos copia la carpeta «Content» del USB a «En mi iPhone → Extract-XISO» y toca Actualizar.\n\nMétodo 2 (.ZIP): mantén pulsada «Content» → «Comprimir» y toca «Importar carpeta .ZIP».",
            openInFilesButton: "Abrir en Archivos",
            refreshButton: "Actualizar",
            directFolderButton: "Selector de carpeta USB",
            extractingZipTitle: "Extrayendo archivo .ZIP...",
            step4AltHint: "Si \"Abrir\" no selecciona carpetas en Feather/iOS: copia «Content» a «En mi iPhone → Extract-XISO» (aparecerá aquí al instante) o comprímela en .ZIP y usa «Importar carpeta .ZIP»."
        )
    case "fr":
        return USBImportL10n(
            importZipButton: "Importer un dossier .ZIP",
            localFoldersTitle: "Dossiers dans Extract-XISO (Sur mon iPhone)",
            localFoldersEmptyHint: "Méthode 1 (plus rapide) : dans l'app Fichiers, copiez le dossier « Content » de la clé USB vers « Sur mon iPhone → Extract-XISO », puis touchez Actualiser.\n\nMéthode 2 (.ZIP) : maintenez le doigt sur « Content » → « Compresser », puis touchez « Importer un dossier .ZIP ».",
            openInFilesButton: "Ouvrir dans Fichiers",
            refreshButton: "Actualiser",
            directFolderButton: "Sélecteur dossier USB",
            extractingZipTitle: "Extraction du fichier .ZIP...",
            step4AltHint: "Si \"Ouvrir\" ne sélectionne pas les dossiers sur Feather/iOS : copiez « Content » dans « Sur mon iPhone → Extract-XISO » ou compressez-le en .ZIP puis importez-le ici."
        )
    case "de":
        return USBImportL10n(
            importZipButton: ".ZIP-Ordner importieren",
            localFoldersTitle: "Ordner in Extract-XISO (Auf meinem iPhone)",
            localFoldersEmptyHint: "Methode 1 (schnellste): Kopiere «Content» in der Dateien-App vom USB-Stick nach «Auf meinem iPhone → Extract-XISO» und tippe auf Aktualisieren.\n\nMethode 2 (.ZIP): Halte «Content» gedrückt → «Komprimieren» und tippe auf «.ZIP-Ordner importieren».",
            openInFilesButton: "In Dateien öffnen",
            refreshButton: "Aktualisieren",
            directFolderButton: "USB-Ordnerauswahl",
            extractingZipTitle: ".ZIP-Archiv wird entpackt...",
            step4AltHint: "Falls \"Öffnen\" unter Feather/iOS keine Ordner auswählt: kopiere «Content» nach «Auf meinem iPhone → Extract-XISO» oder komprimiere ihn als .ZIP."
        )
    case "pt":
        return USBImportL10n(
            importZipButton: "Importar pasta .ZIP",
            localFoldersTitle: "Pastas em Extract-XISO (No Meu iPhone)",
            localFoldersEmptyHint: "Método 1 (mais rápido): no app Arquivos copie «Content» do USB para «No Meu iPhone → Extract-XISO» e toque em Atualizar.\n\nMétodo 2 (.ZIP): pressione e segure «Content» → «Comprimir» e toque em «Importar pasta .ZIP».",
            openInFilesButton: "Abrir em Arquivos",
            refreshButton: "Atualizar",
            directFolderButton: "Seletor de pasta USB",
            extractingZipTitle: "Extraindo arquivo .ZIP...",
            step4AltHint: "Se \"Abrir\" não selecionar pastas no Feather/iOS: copie «Content» para «No Meu iPhone → Extract-XISO» ou comprima em .ZIP e importe aqui."
        )
    case "ru":
        return USBImportL10n(
            importZipButton: "Импорт папки .ZIP",
            localFoldersTitle: "Папки в Extract-XISO (На iPhone)",
            localFoldersEmptyHint: "Способ 1 (быстрее): в «Файлах» скопируйте папку «Content» с USB в «На iPhone → Extract-XISO» и нажмите Обновить.\n\nСпособ 2 (.ZIP): удерживайте «Content» → «Сжать», затем нажмите «Импорт папки .ZIP».",
            openInFilesButton: "Открыть в Файлах",
            refreshButton: "Обновить",
            directFolderButton: "Выбор папки USB",
            extractingZipTitle: "Распаковка .ZIP...",
            step4AltHint: "Если кнопка «Открыть» не выбирает папки: скопируйте «Content» в «На iPhone → Extract-XISO» или сожмите в .ZIP и импортируйте здесь."
        )
    case "ja":
        return USBImportL10n(
            importZipButton: ".ZIPフォルダを読み込む",
            localFoldersTitle: "Extract-XISO内のフォルダ (このiPhone内)",
            localFoldersEmptyHint: "方法1（最速）：Apple「ファイル」アプリでUSBの「Content」を「このiPhone内 → Extract-XISO」にコピーし、更新をタップします。\n\n方法2（.ZIP）：「Content」を長押し →「圧縮」し、「.ZIPフォルダを読み込む」をタップします。",
            openInFilesButton: "ファイルで開く",
            refreshButton: "更新",
            directFolderButton: "USBフォルダ選択",
            extractingZipTitle: ".ZIPを展開中...",
            step4AltHint: "「開く」でフォルダ選択できない場合は、「Content」を「このiPhone内 → Extract-XISO」にコピーするか、.ZIPに圧縮して読み込んでください。"
        )
    case "zh-Hans":
        return USBImportL10n(
            importZipButton: "导入 .ZIP 文件夹",
            localFoldersTitle: "Extract-XISO 中的文件夹（我的 iPhone）",
            localFoldersEmptyHint: "方法 1（最快）：在“文件”App 中将 U 盘的“Content”文件夹复制到“我的 iPhone → Extract-XISO”，然后点击刷新。\n\n方法 2（.ZIP）：长按“Content”→“压缩”，然后点击“导入 .ZIP 文件夹”。",
            openInFilesButton: "在“文件”中打开",
            refreshButton: "刷新",
            directFolderButton: "直接选择 USB 文件夹",
            extractingZipTitle: "正在解压 .ZIP...",
            step4AltHint: "如果“打开”无法选择文件夹：请将“Content”复制到“我的 iPhone → Extract-XISO”，或将其压缩为 .ZIP 后在此导入。"
        )
    case "zh-Hant":
        return USBImportL10n(
            importZipButton: "匯入 .ZIP 資料夾",
            localFoldersTitle: "Extract-XISO 中的資料夾（我的 iPhone）",
            localFoldersEmptyHint: "方法 1（最快）：在「檔案」App 將 USB 的「Content」資料夾複製到「我的 iPhone → Extract-XISO」，然後點一下重新整理。\n\n方法 2（.ZIP）：長按「Content」→「壓縮」，然後點一下「匯入 .ZIP 資料夾」。",
            openInFilesButton: "在「檔案」中開啟",
            refreshButton: "重新整理",
            directFolderButton: "直接選擇 USB 資料夾",
            extractingZipTitle: "正在解壓縮 .ZIP...",
            step4AltHint: "若「開啟」無法選取資料夾：請將「Content」複製到「我的 iPhone → Extract-XISO」，或壓縮成 .ZIP 後在此匯入。"
        )
    case "ko":
        return USBImportL10n(
            importZipButton: ".ZIP 폴더 가져오기",
            localFoldersTitle: "Extract-XISO 폴더 (나의 iPhone)",
            localFoldersEmptyHint: "방법 1(가장 빠름): Apple 파일 앱에서 USB의 «Content» 폴더를 «나의 iPhone → Extract-XISO»로 복사한 뒤 새로고침을 누르세요.\n\n방법 2(.ZIP): «Content» 길게 누르기 → «압축» 후 «.ZIP 폴더 가져오기»를 누르세요.",
            openInFilesButton: "파일에서 열기",
            refreshButton: "새로고침",
            directFolderButton: "USB 폴더 직접 선택",
            extractingZipTitle: ".ZIP 압축 해제 중...",
            step4AltHint: "«열기»로 폴더가 선택되지 않으면 «Content»를 «나의 iPhone → Extract-XISO»에 복사하거나 .ZIP으로 압축해 가져오세요."
        )
    case "ar":
        return USBImportL10n(
            importZipButton: "استيراد مجلد .ZIP",
            localFoldersTitle: "مجلدات Extract-XISO (على iPhone)",
            localFoldersEmptyHint: "الطريقة 1 (الأسرع): في تطبيق الملفات انسخ مجلد «Content» من USB إلى «على iPhone ← Extract-XISO» ثم اضغط تحديث.\n\nالطريقة 2 (.ZIP): اضغط مطولاً على «Content» ← «ضغط» ثم اضغط «استيراد مجلد .ZIP».",
            openInFilesButton: "فتح في الملفات",
            refreshButton: "تحديث",
            directFolderButton: "اختيار مجلد USB مباشر",
            extractingZipTitle: "جاري فك ضغط .ZIP...",
            step4AltHint: "إذا لم يعمل زر «فتح» للمجلدات: انسخ «Content» إلى «على iPhone ← Extract-XISO» أو اضغطه كملف .ZIP واستورده هنا."
        )
    case "hi":
        return USBImportL10n(
            importZipButton: ".ZIP फ़ोल्डर इम्पोर्ट करें",
            localFoldersTitle: "Extract-XISO फ़ोल्डर (मेरे iPhone पर)",
            localFoldersEmptyHint: "तरीका 1 (सबसे तेज़): Apple Files ऐप में USB से «Content» फ़ोल्डर को «On My iPhone → Extract-XISO» में कॉपी करें और रिफ्रेश दबाएं।\n\nतरीका 2 (.ZIP): «Content» को दबाकर रखें → «Compress» करें और «.ZIP फ़ोल्डर इम्पोर्ट करें» चुनें।",
            openInFilesButton: "Files में खोलें",
            refreshButton: "रिफ्रेश",
            directFolderButton: "सीधा USB फ़ोल्डर चुनें",
            extractingZipTitle: ".ZIP निकाला जा रहा है...",
            step4AltHint: "यदि \"Open\" फ़ोल्डर नहीं चुनता: «Content» को «On My iPhone → Extract-XISO» में कॉपी करें या .ZIP बनाकर इम्पोर्ट करें।"
        )
    case "tr":
        return USBImportL10n(
            importZipButton: ".ZIP Klasörü İçe Aktar",
            localFoldersTitle: "Extract-XISO Klasörleri (iPhone'umda)",
            localFoldersEmptyHint: "Yöntem 1 (en hızlı): Dosyalar uygulamasında USB'deki «Content» klasörünü «iPhone'umda → Extract-XISO» içine kopyalayın ve Yenile'ye dokunun.\n\nYöntem 2 (.ZIP): «Content» üzerine basılı tutun → «Sıkıştır», ardından «.ZIP Klasörü İçe Aktar»a dokunun.",
            openInFilesButton: "Dosyalar'da Aç",
            refreshButton: "Yenile",
            directFolderButton: "Doğrudan USB Klasörü",
            extractingZipTitle: ".ZIP çıkarılıyor...",
            step4AltHint: "\"Aç\" klasör seçmiyorsa: «Content» klasörünü «iPhone'umda → Extract-XISO» içine kopyalayın veya .ZIP yapıp buradan içe aktarın."
        )
    case "nl":
        return USBImportL10n(
            importZipButton: ".ZIP-map importeren",
            localFoldersTitle: "Mappen in Extract-XISO (Op mijn iPhone)",
            localFoldersEmptyHint: "Methode 1 (snelst): kopieer «Content» in de Bestanden-app van USB naar «Op mijn iPhone → Extract-XISO» en tik op Vernieuwen.\n\nMethode 2 (.ZIP): houd «Content» ingedrukt → «Comprimeer» en tik op «.ZIP-map importeren».",
            openInFilesButton: "Open in Bestanden",
            refreshButton: "Vernieuwen",
            directFolderButton: "Directe USB-mapkiezer",
            extractingZipTitle: ".ZIP wordt uitgepakt...",
            step4AltHint: "Werkt \"Open\" niet voor mappen? Kopieer «Content» naar «Op mijn iPhone → Extract-XISO» of comprimeer als .ZIP en importeer hier."
        )
    case "pl":
        return USBImportL10n(
            importZipButton: "Importuj folder .ZIP",
            localFoldersTitle: "Foldery w Extract-XISO (Na moim iPhonie)",
            localFoldersEmptyHint: "Metoda 1 (najszybsza): w aplikacji Pliki skopiuj «Content» z USB do «Na moim iPhonie → Extract-XISO» i kliknij Odśwież.\n\nMetoda 2 (.ZIP): przytrzymaj «Content» → «Kompresuj», a potem kliknij «Importuj folder .ZIP».",
            openInFilesButton: "Otwórz w Plikach",
            refreshButton: "Odśwież",
            directFolderButton: "Wybór folderu USB",
            extractingZipTitle: "Rozpakowywanie .ZIP...",
            step4AltHint: "Jeśli przycisk «Otwórz» nie wybiera folderów: skopiuj «Content» do «Na moim iPhonie → Extract-XISO» lub spakuj do .ZIP i zaimportuj tutaj."
        )
    case "sv":
        return USBImportL10n(
            importZipButton: "Importera .ZIP-mapp",
            localFoldersTitle: "Mappar i Extract-XISO (På min iPhone)",
            localFoldersEmptyHint: "Metod 1 (snabbast): kopiera «Content» i Filer-appen från USB till «På min iPhone → Extract-XISO» och tryck Uppdatera.\n\nMetod 2 (.ZIP): håll ned på «Content» → «Komprimera» och tryck «Importera .ZIP-mapp».",
            openInFilesButton: "Öppna i Filer",
            refreshButton: "Uppdatera",
            directFolderButton: "Direkt USB-mappväljare",
            extractingZipTitle: "Packar upp .ZIP...",
            step4AltHint: "Om \"Öppna\" inte väljer mappar: kopiera «Content» till «På min iPhone → Extract-XISO» eller komprimera till .ZIP och importera här."
        )
    case "uk":
        return USBImportL10n(
            importZipButton: "Імпорт папки .ZIP",
            localFoldersTitle: "Папки в Extract-XISO (На iPhone)",
            localFoldersEmptyHint: "Спосіб 1 (найшвидший): у «Файлах» скопіюйте «Content» з USB у «На iPhone → Extract-XISO» і натисніть Оновити.\n\nСпосіб 2 (.ZIP): утримуйте «Content» → «Стиснути», потім натисніть «Імпорт папки .ZIP».",
            openInFilesButton: "Відкрити у Файлах",
            refreshButton: "Оновити",
            directFolderButton: "Прямий вибір папки USB",
            extractingZipTitle: "Розпакування .ZIP...",
            step4AltHint: "Якщо кнопка «Відкрити» не вибирає папки: скопіюйте «Content» у «На iPhone → Extract-XISO» або стисніть у .ZIP та імпортуйте тут."
        )
    case "vi":
        return USBImportL10n(
            importZipButton: "Nhập thư mục .ZIP",
            localFoldersTitle: "Thư mục trong Extract-XISO (Trên iPhone)",
            localFoldersEmptyHint: "Cách 1 (nhanh nhất): trong ứng dụng Tệp, sao chép «Content» từ USB vào «Trên iPhone → Extract-XISO» rồi nhấn Làm mới.\n\nCách 2 (.ZIP): nhấn giữ «Content» → «Nén», rồi nhấn «Nhập thư mục .ZIP».",
            openInFilesButton: "Mở trong Tệp",
            refreshButton: "Làm mới",
            directFolderButton: "Chọn thư mục USB trực tiếp",
            extractingZipTitle: "Đang giải nén .ZIP...",
            step4AltHint: "Nếu nút \"Mở\" không chọn được thư mục: sao chép «Content» vào «Trên iPhone → Extract-XISO» hoặc nén thành .ZIP rồi nhập tại đây."
        )
    case "th":
        return USBImportL10n(
            importZipButton: "นำเข้าโฟลเดอร์ .ZIP",
            localFoldersTitle: "โฟลเดอร์ใน Extract-XISO (ใน iPhone ของฉัน)",
            localFoldersEmptyHint: "วิธีที่ 1 (เร็วสุด): ในแอปไฟล์คัดลอก «Content» จาก USB ไปที่ «ใน iPhone ของฉัน → Extract-XISO» แล้วแตะรีเฟรช\n\nวิธีที่ 2 (.ZIP): กดค้างที่ «Content» → «บีบอัด» แล้วแตะ «นำเข้าโฟลเดอร์ .ZIP»",
            openInFilesButton: "เปิดในแอปไฟล์",
            refreshButton: "รีเฟรช",
            directFolderButton: "เลือกโฟลเดอร์ USB โดยตรง",
            extractingZipTitle: "กำลังแตกไฟล์ .ZIP...",
            step4AltHint: "หากปุ่ม \"เปิด\" ไม่เลือกโฟลเดอร์: คัดลอก «Content» ไปที่ «ใน iPhone ของฉัน → Extract-XISO» หรือบีบอัดเป็น .ZIP แล้วนำเข้าที่นี่"
        )
    case "id":
        return USBImportL10n(
            importZipButton: "Impor Folder .ZIP",
            localFoldersTitle: "Folder di Extract-XISO (Di iPhone Saya)",
            localFoldersEmptyHint: "Cara 1 (tercepat): di app File salin «Content» dari USB ke «Di iPhone Saya → Extract-XISO» lalu ketuk Segarkan.\n\nCara 2 (.ZIP): tekan lama «Content» → «Kompres», lalu ketuk «Impor Folder .ZIP».",
            openInFilesButton: "Buka di File",
            refreshButton: "Segarkan",
            directFolderButton: "Pilih Folder USB Langsung",
            extractingZipTitle: "Mengekstrak .ZIP...",
            step4AltHint: "Jika tombol \"Buka\" tidak memilih folder: salin «Content» ke «Di iPhone Saya → Extract-XISO» atau kompres jadi .ZIP lalu impor di sini."
        )
    case "cs":
        return USBImportL10n(
            importZipButton: "Importovat složku .ZIP",
            localFoldersTitle: "Složky v Extract-XISO (V mém iPhonu)",
            localFoldersEmptyHint: "Metoda 1 (nejrychlejší): v aplikaci Soubory zkopírujte «Content» z USB do «V mém iPhonu → Extract-XISO» a klepněte na Obnovit.\n\nMetoda 2 (.ZIP): podržte «Content» → «Komprimovat» a klepněte na «Importovat složku .ZIP».",
            openInFilesButton: "Otevřít v Souborech",
            refreshButton: "Obnovit",
            directFolderButton: "Přímý výběr složky USB",
            extractingZipTitle: "Rozbalování .ZIP...",
            step4AltHint: "Pokud tlačítko «Otevřít» nevybírá složky: zkopírujte «Content» do «V mém iPhonu → Extract-XISO» nebo ji zabalte do .ZIP a importujte zde."
        )
    case "el":
        return USBImportL10n(
            importZipButton: "Εισαγωγή φακέλου .ZIP",
            localFoldersTitle: "Φάκελοι στο Extract-XISO (Στο iPhone μου)",
            localFoldersEmptyHint: "Μέθοδος 1 (πιο γρήγορη): στην εφαρμογή Αρχεία αντιγράψτε το «Content» από το USB στο «Στο iPhone μου → Extract-XISO» και πατήστε Ανανέωση.\n\nΜέθοδος 2 (.ZIP): πατήστε παρατεταμένα «Content» → «Συμπίεση» και πατήστε «Εισαγωγή φακέλου .ZIP».",
            openInFilesButton: "Άνοιγμα στα Αρχεία",
            refreshButton: "Ανανέωση",
            directFolderButton: "Άμεση επιλογή φακέλου USB",
            extractingZipTitle: "Αποσυμπίεση .ZIP...",
            step4AltHint: "Αν το «Άνοιγμα» δεν επιλέγει φακέλους: αντιγράψτε το «Content» στο «Στο iPhone μου → Extract-XISO» ή συμπιέστε το σε .ZIP και εισάγετέ το εδώ."
        )
    case "ro":
        return USBImportL10n(
            importZipButton: "Importă folder .ZIP",
            localFoldersTitle: "Foldere în Extract-XISO (Pe iPhone)",
            localFoldersEmptyHint: "Metoda 1 (cea mai rapidă): în aplicația Fișiere copiază «Content» de pe USB în «Pe iPhone → Extract-XISO» și apasă Reîmprospătare.\n\nMetoda 2 (.ZIP): ține apăsat pe «Content» → «Comprimare», apoi apasă «Importă folder .ZIP».",
            openInFilesButton: "Deschide în Fișiere",
            refreshButton: "Reîmprospătare",
            directFolderButton: "Selector folder USB",
            extractingZipTitle: "Se extrage .ZIP...",
            step4AltHint: "Dacă «Deschide» nu selectează foldere: copiază «Content» în «Pe iPhone → Extract-XISO» sau comprimă-l în .ZIP și importă-l aici."
        )
    case "hu":
        return USBImportL10n(
            importZipButton: ".ZIP mappa importálása",
            localFoldersTitle: "Mappák az Extract-XISO-ban (Az iPhone-omon)",
            localFoldersEmptyHint: "1. módszer (leggyorsabb): a Fájlok appban másold a «Content» mappát az USB-ről az «Az iPhone-omon → Extract-XISO» mappába, majd koppints a Frissítésre.\n\n2. módszer (.ZIP): tartsd nyomva a «Content» mappát → «Tömörítés», majd koppints a «.ZIP mappa importálása» gombra.",
            openInFilesButton: "Megnyitás Fájlokban",
            refreshButton: "Frissítés",
            directFolderButton: "Közvetlen USB mappaválasztó",
            extractingZipTitle: ".ZIP kicsomagolása...",
            step4AltHint: "Ha a «Megnyitás» nem választ ki mappákat: másold a «Content» mappát az «Az iPhone-omon → Extract-XISO» mappába vagy tömörítsd .ZIP-be és importáld itt."
        )
    default: // English
        return USBImportL10n(
            importZipButton: "Import .ZIP Folder",
            localFoldersTitle: "Folders in Extract-XISO (On My iPhone)",
            localFoldersEmptyHint: "Method 1 (fastest): In Apple's Files app, copy the «Content» folder from your USB drive into «On My iPhone → Extract-XISO», then tap Refresh above.\n\nMethod 2 (.ZIP): Long-press «Content» (or a single game folder) in Files → «Compress», then tap «Import .ZIP Folder» above.",
            openInFilesButton: "Open in Files",
            refreshButton: "Refresh",
            directFolderButton: "USB Folder Picker",
            extractingZipTitle: "Extracting .ZIP archive...",
            step4AltHint: "If iOS/Feather's \"Open\" button does not select folders: copy «Content» into «On My iPhone → Extract-XISO» using Apple Files (it appears right inside the app!), or compress it to .ZIP and use «Import .ZIP Folder»."
        )
    }
}

/// Localized strings for GOD (SVOD) -> XISO streaming progress, cancel, validation badge, and source DataXXXX cleanup across all 25 languages.
struct GodConvertL10n {
    let convertingPrefix: String
    let cancelButton: String
    let cancelledStatus: String
    let openInExtractButton: String
    let deleteSourceButton: String
    let deleteSourceAlertTitle: String
    let deleteSourceAlertMessage: String
    let deleteConfirmButton: String
    let deletedSourceStatus: String
    let validXisoBadge: String
}

func getGodConvertStrings(for choice: String) -> GodConvertL10n {
    let code = resolveIOSLanguageCode(choice)
    switch code {
    case "it":
        return GodConvertL10n(
            convertingPrefix: "Conversione",
            cancelButton: "Annulla",
            cancelledStatus: "Conversione annullata.",
            openInExtractButton: "Apri in Estrai XISO",
            deleteSourceButton: "Elimina DataXXXX",
            deleteSourceAlertTitle: "Eliminare i file sorgente GOD?",
            deleteSourceAlertMessage: "Verranno eliminati i file Data0000... (e l'eventuale header) per liberare spazio su iPhone. Il file .iso creato verrà mantenuto.",
            deleteConfirmButton: "Elimina",
            deletedSourceStatus: "File sorgente DataXXXX eliminati.",
            validXisoBadge: "XISO valida"
        )
    case "es":
        return GodConvertL10n(
            convertingPrefix: "Convirtiendo",
            cancelButton: "Cancelar",
            cancelledStatus: "Conversión cancelada.",
            openInExtractButton: "Abrir en Extraer XISO",
            deleteSourceButton: "Eliminar DataXXXX",
            deleteSourceAlertTitle: "¿Eliminar archivos fuente GOD?",
            deleteSourceAlertMessage: "Se eliminarán los archivos Data0000... (y el encabezado) para liberar espacio en iPhone. El archivo .iso creado se conservará.",
            deleteConfirmButton: "Eliminar",
            deletedSourceStatus: "Archivos fuente DataXXXX eliminados.",
            validXisoBadge: "XISO válida"
        )
    case "fr":
        return GodConvertL10n(
            convertingPrefix: "Conversion",
            cancelButton: "Annuler",
            cancelledStatus: "Conversion annulée.",
            openInExtractButton: "Ouvrir dans Extraire XISO",
            deleteSourceButton: "Supprimer DataXXXX",
            deleteSourceAlertTitle: "Supprimer les fichiers sources GOD ?",
            deleteSourceAlertMessage: "Supprime les fichiers Data0000... (et l'en-tête) pour libérer de l'espace sur iPhone. Le fichier .iso créé est conservé.",
            deleteConfirmButton: "Supprimer",
            deletedSourceStatus: "Fichiers sources DataXXXX supprimés.",
            validXisoBadge: "XISO valide"
        )
    case "de":
        return GodConvertL10n(
            convertingPrefix: "Konvertiere",
            cancelButton: "Abbrechen",
            cancelledStatus: "Konvertierung abgebrochen.",
            openInExtractButton: "In XISO extrahieren öffnen",
            deleteSourceButton: "DataXXXX löschen",
            deleteSourceAlertTitle: "GOD-Quelldateien löschen?",
            deleteSourceAlertMessage: "Entfernt die Data0000...-Dateien (und den Header), um Speicherplatz auf dem iPhone freizugeben. Die erstellte .iso bleibt erhalten.",
            deleteConfirmButton: "Löschen",
            deletedSourceStatus: "DataXXXX-Quelldateien gelöscht.",
            validXisoBadge: "Gültige XISO"
        )
    case "pt":
        return GodConvertL10n(
            convertingPrefix: "Convertendo",
            cancelButton: "Cancelar",
            cancelledStatus: "Conversão cancelada.",
            openInExtractButton: "Abrir em Extrair XISO",
            deleteSourceButton: "Excluir DataXXXX",
            deleteSourceAlertTitle: "Excluir arquivos fonte GOD?",
            deleteSourceAlertMessage: "Remove os arquivos Data0000... (e o cabeçalho) para liberar espaço no iPhone. O arquivo .iso criado será mantido.",
            deleteConfirmButton: "Excluir",
            deletedSourceStatus: "Arquivos fonte DataXXXX excluídos.",
            validXisoBadge: "XISO válida"
        )
    case "ru":
        return GodConvertL10n(
            convertingPrefix: "Конвертация",
            cancelButton: "Отмена",
            cancelledStatus: "Конвертация отменена.",
            openInExtractButton: "Открыть в Извлечь XISO",
            deleteSourceButton: "Удалить DataXXXX",
            deleteSourceAlertTitle: "Удалить исходные файлы GOD?",
            deleteSourceAlertMessage: "Файлы Data0000... (и заголовок) будут удалены для освобождения места на iPhone. Созданный .iso сохранится.",
            deleteConfirmButton: "Удалить",
            deletedSourceStatus: "Исходные файлы DataXXXX удалены.",
            validXisoBadge: "Валидный XISO"
        )
    case "ja":
        return GodConvertL10n(
            convertingPrefix: "変換中",
            cancelButton: "キャンセル",
            cancelledStatus: "変換をキャンセルしました。",
            openInExtractButton: "XISO展開で開く",
            deleteSourceButton: "DataXXXXを削除",
            deleteSourceAlertTitle: "元のGODファイルを削除しますか？",
            deleteSourceAlertMessage: "iPhoneの容量を空けるためData0000...ファイルとヘッダーを削除します。作成された.isoは保持されます。",
            deleteConfirmButton: "削除",
            deletedSourceStatus: "元のDataXXXXファイルを削除しました。",
            validXisoBadge: "有効なXISO"
        )
    case "zh-Hans":
        return GodConvertL10n(
            convertingPrefix: "正在转换",
            cancelButton: "取消",
            cancelledStatus: "已取消转换。",
            openInExtractButton: "在提取 XISO 中打开",
            deleteSourceButton: "删除 DataXXXX",
            deleteSourceAlertTitle: "删除原始 GOD 文件？",
            deleteSourceAlertMessage: "将删除 Data0000... 文件和头文件以释放 iPhone 存储空间，已生成的 .iso 文件会保留。",
            deleteConfirmButton: "删除",
            deletedSourceStatus: "已删除原始 DataXXXX 文件。",
            validXisoBadge: "有效 XISO"
        )
    case "zh-Hant":
        return GodConvertL10n(
            convertingPrefix: "正在轉換",
            cancelButton: "取消",
            cancelledStatus: "已取消轉換。",
            openInExtractButton: "在解壓 XISO 中開啟",
            deleteSourceButton: "刪除 DataXXXX",
            deleteSourceAlertTitle: "刪除原始 GOD 檔案？",
            deleteSourceAlertMessage: "將刪除 Data0000... 與標頭檔以釋放 iPhone 儲存空間，已建立的 .iso 檔案會保留。",
            deleteConfirmButton: "刪除",
            deletedSourceStatus: "已刪除原始 DataXXXX 檔案。",
            validXisoBadge: "有效 XISO"
        )
    case "ko":
        return GodConvertL10n(
            convertingPrefix: "변환 중",
            cancelButton: "취소",
            cancelledStatus: "변환이 취소되었습니다.",
            openInExtractButton: "XISO 추출에서 열기",
            deleteSourceButton: "DataXXXX 삭제",
            deleteSourceAlertTitle: "원본 GOD 파일을 삭제할까요?",
            deleteSourceAlertMessage: "iPhone 저장 공간을 확보하기 위해 Data0000... 파일과 헤더를 삭제합니다. 생성된 .iso 파일은 유지됩니다.",
            deleteConfirmButton: "삭제",
            deletedSourceStatus: "원본 DataXXXX 파일이 삭제되었습니다.",
            validXisoBadge: "유효한 XISO"
        )
    case "ar":
        return GodConvertL10n(
            convertingPrefix: "جاري التحويل",
            cancelButton: "إلغاء",
            cancelledStatus: "تم إلغاء التحويل.",
            openInExtractButton: "فتح في استخراج XISO",
            deleteSourceButton: "حذف DataXXXX",
            deleteSourceAlertTitle: "حذف ملفات GOD الأصلية؟",
            deleteSourceAlertMessage: "سيتم حذف ملفات Data0000... لتوفير مساحة على iPhone، مع الإبقاء على ملف .iso الجديد.",
            deleteConfirmButton: "حذف",
            deletedSourceStatus: "تم حذف ملفات DataXXXX الأصلية.",
            validXisoBadge: "XISO صالح"
        )
    case "hi":
        return GodConvertL10n(
            convertingPrefix: "कन्वर्ट हो रहा है",
            cancelButton: "रद्द करें",
            cancelledStatus: "रूपांतरण रद्द किया गया।",
            openInExtractButton: "XISO निकालें में खोलें",
            deleteSourceButton: "DataXXXX हटाएँ",
            deleteSourceAlertTitle: "स्रोत GOD फ़ाइलें हटाएँ?",
            deleteSourceAlertMessage: "iPhone पर जगह खाली करने के लिए Data0000... फ़ाइलें हटा दी जाएँगी। नई .iso फ़ाइल सुरक्षित रहेगी।",
            deleteConfirmButton: "हटाएँ",
            deletedSourceStatus: "स्रोत DataXXXX फ़ाइलें हटा दी गईं।",
            validXisoBadge: "मान्य XISO"
        )
    case "tr":
        return GodConvertL10n(
            convertingPrefix: "Dönüştürülüyor",
            cancelButton: "İptal",
            cancelledStatus: "Dönüştürme iptal edildi.",
            openInExtractButton: "XISO Çıkar'da Aç",
            deleteSourceButton: "DataXXXX Sil",
            deleteSourceAlertTitle: "Kaynak GOD dosyaları silinsin mi?",
            deleteSourceAlertMessage: "iPhone'da yer açmak için Data0000... dosyaları (ve başlık) silinir. Oluşturulan .iso korunur.",
            deleteConfirmButton: "Sil",
            deletedSourceStatus: "Kaynak DataXXXX dosyaları silindi.",
            validXisoBadge: "Geçerli XISO"
        )
    case "nl":
        return GodConvertL10n(
            convertingPrefix: "Converteren",
            cancelButton: "Annuleer",
            cancelledStatus: "Conversie geannuleerd.",
            openInExtractButton: "Open in XISO uitpakken",
            deleteSourceButton: "Verwijder DataXXXX",
            deleteSourceAlertTitle: "GOD-bronbestanden verwijderen?",
            deleteSourceAlertMessage: "Verwijdert de Data0000...-bestanden (en header) om opslagruimte op iPhone vrij te maken. Het gemaakte .iso-bestand blijft behouden.",
            deleteConfirmButton: "Verwijder",
            deletedSourceStatus: "DataXXXX-bronbestanden verwijderd.",
            validXisoBadge: "Geldige XISO"
        )
    case "pl":
        return GodConvertL10n(
            convertingPrefix: "Konwertowanie",
            cancelButton: "Anuluj",
            cancelledStatus: "Konwersja anulowana.",
            openInExtractButton: "Otwórz w Wypakuj XISO",
            deleteSourceButton: "Usuń DataXXXX",
            deleteSourceAlertTitle: "Usunąć pliki źródłowe GOD?",
            deleteSourceAlertMessage: "Usuwa pliki Data0000... (i nagłówek), aby zwolnić miejsce na iPhonie. Utworzony plik .iso zostanie zachowany.",
            deleteConfirmButton: "Usuń",
            deletedSourceStatus: "Usunięto pliki źródłowe DataXXXX.",
            validXisoBadge: "Poprawny XISO"
        )
    case "sv":
        return GodConvertL10n(
            convertingPrefix: "Konverterar",
            cancelButton: "Avbryt",
            cancelledStatus: "Konvertering avbruten.",
            openInExtractButton: "Öppna i Extrahera XISO",
            deleteSourceButton: "Radera DataXXXX",
            deleteSourceAlertTitle: "Radera GOD-källfiler?",
            deleteSourceAlertMessage: "Tar bort Data0000...-filerna (och rubrikfilen) för att frigöra utrymme på iPhone. Den skapade .iso-filen sparas.",
            deleteConfirmButton: "Radera",
            deletedSourceStatus: "DataXXXX-källfiler raderade.",
            validXisoBadge: "Giltig XISO"
        )
    case "uk":
        return GodConvertL10n(
            convertingPrefix: "Конвертація",
            cancelButton: "Скасувати",
            cancelledStatus: "Конвертацію скасовано.",
            openInExtractButton: "Відкрити у Витягти XISO",
            deleteSourceButton: "Видалити DataXXXX",
            deleteSourceAlertTitle: "Видалити вихідні файли GOD?",
            deleteSourceAlertMessage: "Файли Data0000... (і заголовок) буде видалено для звільнення місця на iPhone. Створений .iso збережеться.",
            deleteConfirmButton: "Видалити",
            deletedSourceStatus: "Вихідні файли DataXXXX видалено.",
            validXisoBadge: "Валідний XISO"
        )
    case "vi":
        return GodConvertL10n(
            convertingPrefix: "Đang chuyển đổi",
            cancelButton: "Hủy",
            cancelledStatus: "Đã hủy chuyển đổi.",
            openInExtractButton: "Mở trong Giải nén XISO",
            deleteSourceButton: "Xóa DataXXXX",
            deleteSourceAlertTitle: "Xóa tệp nguồn GOD?",
            deleteSourceAlertMessage: "Xóa các tệp Data0000... (và tệp header) để giải phóng dung lượng iPhone. Tệp .iso mới vẫn được giữ lại.",
            deleteConfirmButton: "Xóa",
            deletedSourceStatus: "Đã xóa tệp nguồn DataXXXX.",
            validXisoBadge: "XISO hợp lệ"
        )
    case "th":
        return GodConvertL10n(
            convertingPrefix: "กำลังแปลง",
            cancelButton: "ยกเลิก",
            cancelledStatus: "ยกเลิกการแปลงแล้ว",
            openInExtractButton: "เปิดในแตกไฟล์ XISO",
            deleteSourceButton: "ลบ DataXXXX",
            deleteSourceAlertTitle: "ลบไฟล์ต้นฉบับ GOD หรือไม่?",
            deleteSourceAlertMessage: "ลบไฟล์ Data0000... (และไฟล์ส่วนหัว) เพื่อเพิ่มพื้นที่ว่างบน iPhone โดยไฟล์ .iso ที่สร้างจะยังคงอยู่",
            deleteConfirmButton: "ลบ",
            deletedSourceStatus: "ลบไฟล์ต้นฉบับ DataXXXX แล้ว",
            validXisoBadge: "XISO ถูกต้อง"
        )
    case "id":
        return GodConvertL10n(
            convertingPrefix: "Mengonversi",
            cancelButton: "Batal",
            cancelledStatus: "Konversi dibatalkan.",
            openInExtractButton: "Buka di Ekstrak XISO",
            deleteSourceButton: "Hapus DataXXXX",
            deleteSourceAlertTitle: "Hapus file sumber GOD?",
            deleteSourceAlertMessage: "Menghapus file Data0000... (dan header) untuk mengosongkan ruang iPhone. File .iso yang dibuat tetap disimpan.",
            deleteConfirmButton: "Hapus",
            deletedSourceStatus: "File sumber DataXXXX dihapus.",
            validXisoBadge: "XISO valid"
        )
    case "cs":
        return GodConvertL10n(
            convertingPrefix: "Převod",
            cancelButton: "Zrušit",
            cancelledStatus: "Převod zrušen.",
            openInExtractButton: "Otevřít v Extrahovat XISO",
            deleteSourceButton: "Smazat DataXXXX",
            deleteSourceAlertTitle: "Smazat zdrojové soubory GOD?",
            deleteSourceAlertMessage: "Odebere soubory Data0000... (a hlavičku) pro uvolnění místa na iPhonu. Vytvořený soubor .iso zůstane.",
            deleteConfirmButton: "Smazat",
            deletedSourceStatus: "Zdrojové soubory DataXXXX smazány.",
            validXisoBadge: "Platné XISO"
        )
    case "el":
        return GodConvertL10n(
            convertingPrefix: "Μετατροπή",
            cancelButton: "Ακύρωση",
            cancelledStatus: "Η μετατροπή ακυρώθηκε.",
            openInExtractButton: "Άνοιγμα σε Εξαγωγή XISO",
            deleteSourceButton: "Διαγραφή DataXXXX",
            deleteSourceAlertTitle: "Διαγραφή αρχείων πηγής GOD;",
            deleteSourceAlertMessage: "Διαγράφει τα Data0000... (και την κεφαλίδα) για εξοικονόμηση χώρου στο iPhone. Το νέο .iso διατηρείται.",
            deleteConfirmButton: "Διαγραφή",
            deletedSourceStatus: "Τα αρχεία DataXXXX διαγράφηκαν.",
            validXisoBadge: "Έγκυρο XISO"
        )
    case "ro":
        return GodConvertL10n(
            convertingPrefix: "Se convertește",
            cancelButton: "Anulează",
            cancelledStatus: "Conversie anulată.",
            openInExtractButton: "Deschide în Extrage XISO",
            deleteSourceButton: "Șterge DataXXXX",
            deleteSourceAlertTitle: "Ștergi fișierele sursă GOD?",
            deleteSourceAlertMessage: "Șterge fișierele Data0000... (și header-ul) pentru a elibera spațiu pe iPhone. Fișierul .iso creat rămâne.",
            deleteConfirmButton: "Șterge",
            deletedSourceStatus: "Fișierele sursă DataXXXX au fost șterse.",
            validXisoBadge: "XISO valid"
        )
    case "hu":
        return GodConvertL10n(
            convertingPrefix: "Konvertálás",
            cancelButton: "Mégse",
            cancelledStatus: "Konvertálás megszakítva.",
            openInExtractButton: "Megnyitás XISO kibontásban",
            deleteSourceButton: "DataXXXX törlése",
            deleteSourceAlertTitle: "Törlöd a forrás GOD fájlokat?",
            deleteSourceAlertMessage: "Törli a Data0000... fájlokat (és a fejlécet) a tárhely felszabadításához iPhone-on. Az új .iso fájl megmarad.",
            deleteConfirmButton: "Törlés",
            deletedSourceStatus: "DataXXXX forrásfájlok törölve.",
            validXisoBadge: "Érvényes XISO"
        )
    default: // English
        return GodConvertL10n(
            convertingPrefix: "Converting",
            cancelButton: "Cancel",
            cancelledStatus: "Conversion cancelled.",
            openInExtractButton: "Open in Extract XISO",
            deleteSourceButton: "Delete DataXXXX",
            deleteSourceAlertTitle: "Delete Source GOD Files?",
            deleteSourceAlertMessage: "Removes the Data0000... files (and companion header) to free storage on your iPhone. The created .iso file will be kept.",
            deleteConfirmButton: "Delete",
            deletedSourceStatus: "Source DataXXXX files deleted.",
            validXisoBadge: "Valid XISO"
        )
    }
}


