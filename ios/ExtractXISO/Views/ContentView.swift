import SwiftUI
import UIKit
import UniformTypeIdentifiers
import Darwin

// MARK: - Multi-Language Localization Engine (25+ Languages + System Auto-Detect)

struct AppLanguageOption: Identifiable, Hashable {
    var id: String { code }
    let code: String
    let nativeName: String
    let englishName: String
}

let SUPPORTED_IOS_LANGUAGES: [AppLanguageOption] = [
    AppLanguageOption(code: "system", nativeName: "Auto (System)", englishName: "System Default"),
    AppLanguageOption(code: "en", nativeName: "English", englishName: "English"),
    AppLanguageOption(code: "it", nativeName: "Italiano", englishName: "Italian"),
    AppLanguageOption(code: "es", nativeName: "Español", englishName: "Spanish"),
    AppLanguageOption(code: "fr", nativeName: "Français", englishName: "French"),
    AppLanguageOption(code: "de", nativeName: "Deutsch", englishName: "German"),
    AppLanguageOption(code: "pt", nativeName: "Português", englishName: "Portuguese"),
    AppLanguageOption(code: "ru", nativeName: "Русский", englishName: "Russian"),
    AppLanguageOption(code: "ja", nativeName: "日本語", englishName: "Japanese"),
    AppLanguageOption(code: "zh-Hans", nativeName: "简体中文", englishName: "Chinese (Simplified)"),
    AppLanguageOption(code: "zh-Hant", nativeName: "繁體中文", englishName: "Chinese (Traditional)"),
    AppLanguageOption(code: "ko", nativeName: "한국어", englishName: "Korean"),
    AppLanguageOption(code: "ar", nativeName: "العربية", englishName: "Arabic"),
    AppLanguageOption(code: "hi", nativeName: "हिन्दी", englishName: "Hindi"),
    AppLanguageOption(code: "tr", nativeName: "Türkçe", englishName: "Turkish"),
    AppLanguageOption(code: "nl", nativeName: "Nederlands", englishName: "Dutch"),
    AppLanguageOption(code: "pl", nativeName: "Polski", englishName: "Polish"),
    AppLanguageOption(code: "sv", nativeName: "Svenska", englishName: "Swedish"),
    AppLanguageOption(code: "uk", nativeName: "Українська", englishName: "Ukrainian"),
    AppLanguageOption(code: "vi", nativeName: "Tiếng Việt", englishName: "Vietnamese"),
    AppLanguageOption(code: "th", nativeName: "ไทย", englishName: "Thai"),
    AppLanguageOption(code: "id", nativeName: "Bahasa Indonesia", englishName: "Indonesian"),
    AppLanguageOption(code: "cs", nativeName: "Čeština", englishName: "Czech"),
    AppLanguageOption(code: "el", nativeName: "Ελληνικά", englishName: "Greek"),
    AppLanguageOption(code: "ro", nativeName: "Română", englishName: "Romanian"),
    AppLanguageOption(code: "hu", nativeName: "Magyar", englishName: "Hungarian")
]

struct L10nStrings {
    let settingsTitle: String
    let languageSectionTitle: String
    let searchLanguagePlaceholder: String
    let openIsoButton: String
    let emptyTitle: String
    let emptySubtitle: String
    let searchFilesPlaceholder: String
    let backButton: String
    let folderLabel: String
    let sectorLabel: String
    let filesCountLabel: String
    let extractAllButton: String
    let saveToFilesButton: String
    let doneButton: String
    let readingStatus: String
    let tabExtract: String
    let tabUsbCreate: String
    let usbEmptyTitle: String
    let usbEmptySubtitle: String
    let selectUsbFolderButton: String
    let changeFolderButton: String
    let convertToXisoButton: String
    let createFromFolderButton: String
    let downloadButton: String
    let downloadFolderButton: String
    let openCreatedIsoButton: String
    let savedOnIphoneLabel: String
    let emptyFolderLabel: String
}

func resolveIOSLanguageCode(_ choice: String) -> String {
    let target: String
    if choice == "system" {
        target = (Locale.preferredLanguages.first ?? "en").lowercased()
    } else {
        target = choice.lowercased()
    }
    if target.hasPrefix("zh-hant") || target.hasPrefix("zh-tw") || target.hasPrefix("zh-hk") {
        return "zh-Hant"
    }
    if target.hasPrefix("zh") {
        return "zh-Hans"
    }
    return String(target.split(separator: "-").first ?? "en")
}

func getLocalizedStrings(for choice: String) -> L10nStrings {
    let code = resolveIOSLanguageCode(choice)
    switch code {
    case "it":
        return L10nStrings(
            settingsTitle: "Impostazioni",
            languageSectionTitle: "Lingua Applicazione",
            searchLanguagePlaceholder: "Cerca lingua...",
            openIsoButton: "Apri File XISO",
            emptyTitle: "Nessun file XISO aperto",
            emptySubtitle: "Seleziona un'immagine disco Xbox o Xbox 360 (.iso / .xiso) dall'app File di iPhone per esplorare ed estrarre i file.",
            searchFilesPlaceholder: "Cerca file nell'immagine XISO...",
            backButton: "Indietro",
            folderLabel: "Cartella",
            sectorLabel: "Settore",
            filesCountLabel: "file",
            extractAllButton: "Estrai Tutto in Cartella (-x)",
            saveToFilesButton: "Salva in File",
            doneButton: "Chiudi",
            readingStatus: "Lettura struttura XDVDFS...",
            tabExtract: "Estrai XISO",
            tabUsbCreate: "USB Xbox 360",
            usbEmptyTitle: "Esplora Chiavetta USB Xbox 360",
            usbEmptySubtitle: "Seleziona la chiavetta USB formattata su Xbox per visualizzare tutte le cartelle nascoste (Content, giochi, DLC, aggiornamenti), convertire in XISO o scaricare singoli file su iPhone.",
            selectUsbFolderButton: "Seleziona Chiavetta USB / Cartella",
            changeFolderButton: "Cambia",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Rendi questa cartella XISO",
            downloadButton: "Scarica",
            downloadFolderButton: "Scarica Cartella",
            openCreatedIsoButton: "Apri XISO",
            savedOnIphoneLabel: "Salvato su iPhone",
            emptyFolderLabel: "Cartella vuota"
        )
    case "es":
        return L10nStrings(
            settingsTitle: "Ajustes",
            languageSectionTitle: "Idioma de la aplicación",
            searchLanguagePlaceholder: "Buscar idioma...",
            openIsoButton: "Abrir archivo XISO",
            emptyTitle: "Ningún archivo XISO abierto",
            emptySubtitle: "Selecciona una imagen de disco Xbox o Xbox 360 (.iso / .xiso) desde la app Archivos para explorar y extraer archivos.",
            searchFilesPlaceholder: "Buscar archivos en XISO...",
            backButton: "Atrás",
            folderLabel: "Carpeta",
            sectorLabel: "Sector",
            filesCountLabel: "archivos",
            extractAllButton: "Extraer todo en carpeta (-x)",
            saveToFilesButton: "Guardar en Archivos",
            doneButton: "Cerrar",
            readingStatus: "Leyendo estructura XDVDFS...",
            tabExtract: "Extraer XISO",
            tabUsbCreate: "USB Xbox 360",
            usbEmptyTitle: "Explorar USB Xbox 360",
            usbEmptySubtitle: "Selecciona la unidad USB formateada en Xbox para ver todas las carpetas ocultas (Content, juegos, DLC), convertir a XISO o descargar archivos directamente en el iPhone.",
            selectUsbFolderButton: "Seleccionar USB / Carpeta",
            changeFolderButton: "Cambiar",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Convertir carpeta a XISO",
            downloadButton: "Descargar",
            downloadFolderButton: "Descargar Carpeta",
            openCreatedIsoButton: "Abrir XISO",
            savedOnIphoneLabel: "Guardado en iPhone",
            emptyFolderLabel: "Carpeta vacía"
        )
    case "fr":
        return L10nStrings(
            settingsTitle: "Paramètres",
            languageSectionTitle: "Langue de l'application",
            searchLanguagePlaceholder: "Rechercher une langue...",
            openIsoButton: "Ouvrir fichier XISO",
            emptyTitle: "Aucun fichier XISO ouvert",
            emptySubtitle: "Sélectionnez une image disque Xbox ou Xbox 360 (.iso / .xiso) dans l'app Fichiers pour parcourir et extraire les fichiers.",
            searchFilesPlaceholder: "Rechercher dans XISO...",
            backButton: "Retour",
            folderLabel: "Dossier",
            sectorLabel: "Secteur",
            filesCountLabel: "fichiers",
            extractAllButton: "Tout extraire dans un dossier (-x)",
            saveToFilesButton: "Enregistrer dans Fichiers",
            doneButton: "Fermer",
            readingStatus: "Lecture de la structure XDVDFS...",
            tabExtract: "Extraire XISO",
            tabUsbCreate: "USB Xbox 360",
            usbEmptyTitle: "Explorer clé USB Xbox 360",
            usbEmptySubtitle: "Sélectionnez votre clé USB Xbox pour afficher les dossiers cachés (Content, jeux, DLC), convertir en XISO ou télécharger des fichiers sur iPhone.",
            selectUsbFolderButton: "Sélectionner USB / Dossier",
            changeFolderButton: "Changer",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Convertir dossier en XISO",
            downloadButton: "Télécharger",
            downloadFolderButton: "Télécharger Dossier",
            openCreatedIsoButton: "Ouvrir XISO",
            savedOnIphoneLabel: "Enregistré sur iPhone",
            emptyFolderLabel: "Dossier vide"
        )
    case "de":
        return L10nStrings(
            settingsTitle: "Einstellungen",
            languageSectionTitle: "App-Sprache",
            searchLanguagePlaceholder: "Sprache suchen...",
            openIsoButton: "XISO-Datei öffnen",
            emptyTitle: "Keine XISO-Datei geöffnet",
            emptySubtitle: "Wählen Sie ein Xbox- oder Xbox 360-Abbild (.iso / .xiso) aus der Dateien-App, um Dateien zu durchsuchen und zu extrahieren.",
            searchFilesPlaceholder: "Dateien in XISO suchen...",
            backButton: "Zurück",
            folderLabel: "Ordner",
            sectorLabel: "Sektor",
            filesCountLabel: "Dateien",
            extractAllButton: "Alles in Ordner extrahieren (-x)",
            saveToFilesButton: "In Dateien sichern",
            doneButton: "Schließen",
            readingStatus: "Lese XDVDFS-Struktur...",
            tabExtract: "XISO Extrahieren",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB durchsuchen",
            usbEmptySubtitle: "Wählen Sie Ihren Xbox-USB-Stick aus, um versteckte Ordner (Content, Spiele, DLCs) anzuzeigen, in XISO umzuwandeln oder Dateien direkt herunterzuladen.",
            selectUsbFolderButton: "USB-Stick / Ordner wählen",
            changeFolderButton: "Ändern",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Ordner als XISO erstellen",
            downloadButton: "Download",
            downloadFolderButton: "Ordner laden",
            openCreatedIsoButton: "XISO öffnen",
            savedOnIphoneLabel: "Auf iPhone gespeichert",
            emptyFolderLabel: "Leerer Ordner"
        )
    case "pt":
        return L10nStrings(
            settingsTitle: "Configurações",
            languageSectionTitle: "Idioma do Aplicativo",
            searchLanguagePlaceholder: "Pesquisar idioma...",
            openIsoButton: "Abrir Arquivo XISO",
            emptyTitle: "Nenhum arquivo XISO aberto",
            emptySubtitle: "Selecione uma imagem de disco Xbox ou Xbox 360 (.iso / .xiso) no app Arquivos para explorar e extrair.",
            searchFilesPlaceholder: "Pesquisar arquivos...",
            backButton: "Voltar",
            folderLabel: "Pasta",
            sectorLabel: "Setor",
            filesCountLabel: "arquivos",
            extractAllButton: "Extrair Tudo na Pasta (-x)",
            saveToFilesButton: "Salvar em Arquivos",
            doneButton: "Fechar",
            readingStatus: "Lendo estrutura XDVDFS...",
            tabExtract: "Extrair XISO",
            tabUsbCreate: "USB Xbox 360",
            usbEmptyTitle: "Explorar USB Xbox 360",
            usbEmptySubtitle: "Selecione o pendrive Xbox para ver pastas ocultas (Content, jogos, DLCs), converter em XISO ou baixar arquivos diretamente no iPhone.",
            selectUsbFolderButton: "Selecionar USB / Pasta",
            changeFolderButton: "Alterar",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Converter pasta em XISO",
            downloadButton: "Baixar",
            downloadFolderButton: "Baixar Pasta",
            openCreatedIsoButton: "Abrir XISO",
            savedOnIphoneLabel: "Salvo no iPhone",
            emptyFolderLabel: "Pasta vazia"
        )
    case "ru":
        return L10nStrings(
            settingsTitle: "Настройки",
            languageSectionTitle: "Язык приложения",
            searchLanguagePlaceholder: "Поиск языка...",
            openIsoButton: "Открыть файл XISO",
            emptyTitle: "Файл XISO не открыт",
            emptySubtitle: "Выберите образ диска Xbox или Xbox 360 (.iso / .xiso) в приложении «Файлы» для просмотра и извлечения.",
            searchFilesPlaceholder: "Поиск файлов...",
            backButton: "Назад",
            folderLabel: "Папка",
            sectorLabel: "Сектор",
            filesCountLabel: "файлов",
            extractAllButton: "Извлечь всё в папку (-x)",
            saveToFilesButton: "Сохранить в Файлы",
            doneButton: "Закрыть",
            readingStatus: "Чтение структуры XDVDFS...",
            tabExtract: "Извлечь XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Обзор USB Xbox 360",
            usbEmptySubtitle: "Выберите USB-накопитель Xbox для просмотра скрытых папок (Content, игры, DLC), создания XISO или загрузки файлов на iPhone.",
            selectUsbFolderButton: "Выбрать USB / Папку",
            changeFolderButton: "Изменить",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Создать XISO из папки",
            downloadButton: "Скачать",
            downloadFolderButton: "Скачать папку",
            openCreatedIsoButton: "Открыть XISO",
            savedOnIphoneLabel: "Сохранено на iPhone",
            emptyFolderLabel: "Пустая папка"
        )
    case "ja":
        return L10nStrings(
            settingsTitle: "設定",
            languageSectionTitle: "表示言語",
            searchLanguagePlaceholder: "言語を検索...",
            openIsoButton: "XISOファイルを開く",
            emptyTitle: "XISOが開かれていません",
            emptySubtitle: "「ファイル」アプリからXboxまたはXbox 360ディスクイメージ (.iso / .xiso) を選択して展開します。",
            searchFilesPlaceholder: "ファイルを検索...",
            backButton: "戻る",
            folderLabel: "フォルダ",
            sectorLabel: "セクタ",
            filesCountLabel: "ファイル",
            extractAllButton: "すべてフォルダに展開 (-x)",
            saveToFilesButton: "ファイルに保存",
            doneButton: "閉じる",
            readingStatus: "XDVDFS構造を読み込み中...",
            tabExtract: "XISO展開",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USBエクスプローラー",
            usbEmptySubtitle: "XboxフォーマットのUSBを選択し、隠しフォルダ（Content、ゲーム、DLC）を閲覧してXISO変換またはiPhoneへ直接ダウンロードできます。",
            selectUsbFolderButton: "USBメモリ / フォルダを選択",
            changeFolderButton: "変更",
            convertToXisoButton: "XISO",
            createFromFolderButton: "このフォルダをXISO化",
            downloadButton: "ダウンロード",
            downloadFolderButton: "フォルダを保存",
            openCreatedIsoButton: "XISOを開く",
            savedOnIphoneLabel: "iPhoneに保存済み",
            emptyFolderLabel: "空のフォルダ"
        )
    case "zh-Hans":
        return L10nStrings(
            settingsTitle: "设置",
            languageSectionTitle: "应用语言",
            searchLanguagePlaceholder: "搜索语言...",
            openIsoButton: "打开 XISO 文件",
            emptyTitle: "未打开 XISO 文件",
            emptySubtitle: "从 iPhone“文件”应用中选择 Xbox 或 Xbox 360 镜像 (.iso / .xiso) 以浏览和提取文件。",
            searchFilesPlaceholder: "搜索镜像中的文件...",
            backButton: "返回",
            folderLabel: "文件夹",
            sectorLabel: "扇区",
            filesCountLabel: "个文件",
            extractAllButton: "全部提取到文件夹 (-x)",
            saveToFilesButton: "存储到“文件”",
            doneButton: "关闭",
            readingStatus: "正在读取 XDVDFS 结构...",
            tabExtract: "提取 XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "浏览 Xbox 360 USB",
            usbEmptySubtitle: "选择 Xbox U 盘以显示隐藏目录（Content、游戏、DLC），按需转换为 XISO 或直接下载文件到 iPhone。",
            selectUsbFolderButton: "选择 USB / 文件夹",
            changeFolderButton: "更改",
            convertToXisoButton: "XISO",
            createFromFolderButton: "将此文件夹转为 XISO",
            downloadButton: "下载",
            downloadFolderButton: "下载文件夹",
            openCreatedIsoButton: "打开 XISO",
            savedOnIphoneLabel: "已保存到 iPhone",
            emptyFolderLabel: "空文件夹"
        )
    case "zh-Hant":
        return L10nStrings(
            settingsTitle: "設定",
            languageSectionTitle: "應用程式語言",
            searchLanguagePlaceholder: "搜尋語言...",
            openIsoButton: "開啟 XISO 檔案",
            emptyTitle: "尚未開啟 XISO 檔案",
            emptySubtitle: "從 iPhone「檔案」中選擇 Xbox 或 Xbox 360 映像檔 (.iso / .xiso) 以瀏覽及擷取檔案。",
            searchFilesPlaceholder: "搜尋檔案...",
            backButton: "返回",
            folderLabel: "資料夾",
            sectorLabel: "磁區",
            filesCountLabel: "個檔案",
            extractAllButton: "全部擷取至資料夾 (-x)",
            saveToFilesButton: "儲存到「檔案」",
            doneButton: "關閉",
            readingStatus: "正在讀取 XDVDFS 結構...",
            tabExtract: "擷取 XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "瀏覽 Xbox 360 USB",
            usbEmptySubtitle: "選擇 Xbox 隨身碟以顯示隱藏目錄（Content、遊戲、DLC），自由轉換為 XISO 或直接下載檔案到 iPhone。",
            selectUsbFolderButton: "選擇 USB / 資料夾",
            changeFolderButton: "變更",
            convertToXisoButton: "XISO",
            createFromFolderButton: "將此資料夾轉為 XISO",
            downloadButton: "下載",
            downloadFolderButton: "下載資料夾",
            openCreatedIsoButton: "開啟 XISO",
            savedOnIphoneLabel: "已儲存至 iPhone",
            emptyFolderLabel: "空資料夾"
        )
    case "ko":
        return L10nStrings(
            settingsTitle: "설정",
            languageSectionTitle: "앱 언어",
            searchLanguagePlaceholder: "언어 검색...",
            openIsoButton: "XISO 파일 열기",
            emptyTitle: "열린 XISO 파일 없음",
            emptySubtitle: "파일 앱에서 Xbox 또는 Xbox 360 디스크 이미지(.iso / .xiso)를 선택하여 파일을 탐색하고 추출하세요.",
            searchFilesPlaceholder: "파일 검색...",
            backButton: "뒤로",
            folderLabel: "폴더",
            sectorLabel: "섹터",
            filesCountLabel: "파일",
            extractAllButton: "폴더로 전체 추출 (-x)",
            saveToFilesButton: "파일 앱에 저장",
            doneButton: "닫기",
            readingStatus: "XDVDFS 구조 읽는 중...",
            tabExtract: "XISO 추출",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB 탐색기",
            usbEmptySubtitle: "Xbox 포맷 USB를 선택하여 숨겨진 Content 폴더, 게임, DLC를 확인하고 XISO로 변환하거나 iPhone에 직접 다운로드하세요.",
            selectUsbFolderButton: "USB / 폴더 선택",
            changeFolderButton: "변경",
            convertToXisoButton: "XISO",
            createFromFolderButton: "이 폴더를 XISO로 생성",
            downloadButton: "다운로드",
            downloadFolderButton: "폴더 다운로드",
            openCreatedIsoButton: "XISO 열기",
            savedOnIphoneLabel: "iPhone에 저장됨",
            emptyFolderLabel: "빈 폴더"
        )
    case "ar":
        return L10nStrings(
            settingsTitle: "الإعدادات",
            languageSectionTitle: "لغة التطبيق",
            searchLanguagePlaceholder: "ابحث عن اللغة...",
            openIsoButton: "فتح ملف XISO",
            emptyTitle: "لم يتم فتح ملف XISO",
            emptySubtitle: "اختر صورة قرص Xbox أو Xbox 360 (.iso / .xiso) من تطبيق الملفات لتصفح واستخراج الملفات.",
            searchFilesPlaceholder: "البحث عن ملفات...",
            backButton: "رجوع",
            folderLabel: "مجلد",
            sectorLabel: "قطاع",
            filesCountLabel: "ملفات",
            extractAllButton: "استخراج الكل إلى مجلد (-x)",
            saveToFilesButton: "حفظ في الملفات",
            doneButton: "إغلاق",
            readingStatus: "جاري قراءة بنية XDVDFS...",
            tabExtract: "استخراج XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "مستكشف Xbox 360 USB",
            usbEmptySubtitle: "اختر فلاش Xbox لعرض المجلدات المخفية (Content والألعاب وDLC) وتحويلها إلى XISO أو تنزيل الملفات مباشرة على iPhone.",
            selectUsbFolderButton: "اختر USB / مجلد",
            changeFolderButton: "تغيير",
            convertToXisoButton: "XISO",
            createFromFolderButton: "تحويل هذا المجلد إلى XISO",
            downloadButton: "تنزيل",
            downloadFolderButton: "تنزيل المجلد",
            openCreatedIsoButton: "فتح XISO",
            savedOnIphoneLabel: "تم الحفظ على iPhone",
            emptyFolderLabel: "مجلد فارغ"
        )
    case "hi":
        return L10nStrings(
            settingsTitle: "सेटिंग्स",
            languageSectionTitle: "ऐप की भाषा",
            searchLanguagePlaceholder: "भाषा खोजें...",
            openIsoButton: "XISO फ़ाइल खोलें",
            emptyTitle: "कोई XISO फ़ाइल नहीं खुली",
            emptySubtitle: "फ़ाइलें ब्राउज़ करने और निकालने के लिए Files ऐप से Xbox या Xbox 360 इमेज (.iso / .xiso) चुनें।",
            searchFilesPlaceholder: "XISO में फ़ाइलें खोजें...",
            backButton: "वापस",
            folderLabel: "फ़ोल्डर",
            sectorLabel: "सेक्टर",
            filesCountLabel: "फ़ाइलें",
            extractAllButton: "सभी को फ़ोल्डर में निकालें (-x)",
            saveToFilesButton: "Files में सहेजें",
            doneButton: "बंद करें",
            readingStatus: "XDVDFS संरचना पढ़ी जा रही है...",
            tabExtract: "XISO निकालें",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB एक्सप्लोरर",
            usbEmptySubtitle: "छिपे हुए फ़ोल्डर (Content, गेम्स, DLC) देखने, XISO बनाने या फ़ाइलें सीधे iPhone पर डाउनलोड करने के लिए Xbox USB चुनें।",
            selectUsbFolderButton: "Xbox USB / फ़ोल्डर चुनें",
            changeFolderButton: "बदलें",
            convertToXisoButton: "XISO",
            createFromFolderButton: "इस फ़ोल्डर को XISO बनाएं",
            downloadButton: "डाउनलोड",
            downloadFolderButton: "फ़ोल्डर डाउनलोड करें",
            openCreatedIsoButton: "XISO खोलें",
            savedOnIphoneLabel: "iPhone पर सहेजा गया",
            emptyFolderLabel: "खाली फ़ोल्डर"
        )
    case "tr":
        return L10nStrings(
            settingsTitle: "Ayarlar",
            languageSectionTitle: "Uygulama Dili",
            searchLanguagePlaceholder: "Dil ara...",
            openIsoButton: "XISO Dosyası Aç",
            emptyTitle: "Açık XISO Dosyası Yok",
            emptySubtitle: "Dosyaları incelemek ve çıkarmak için Dosyalar uygulamasından bir Xbox veya Xbox 360 imajı (.iso / .xiso) seçin.",
            searchFilesPlaceholder: "XISO içinde dosya ara...",
            backButton: "Geri",
            folderLabel: "Klasör",
            sectorLabel: "Sektör",
            filesCountLabel: "dosya",
            extractAllButton: "Tümünü Klasöre Çıkar (-x)",
            saveToFilesButton: "Dosyalara Kaydet",
            doneButton: "Kapat",
            readingStatus: "XDVDFS yapısı okunuyor...",
            tabExtract: "XISO Çıkar",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB Gezgini",
            usbEmptySubtitle: "Gizli klasörleri (Content, oyunlar, DLC) görmek, XISO oluşturmak veya dosyaları iPhone'a indirmek için Xbox USB belleğinizi seçin.",
            selectUsbFolderButton: "Xbox USB / Klasör Seç",
            changeFolderButton: "Değiştir",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Bu Klasörü XISO Yap",
            downloadButton: "İndir",
            downloadFolderButton: "Klasörü İndir",
            openCreatedIsoButton: "XISO Aç",
            savedOnIphoneLabel: "iPhone'a kaydedildi",
            emptyFolderLabel: "Boş klasör"
        )
    case "nl":
        return L10nStrings(
            settingsTitle: "Instellingen",
            languageSectionTitle: "App-taal",
            searchLanguagePlaceholder: "Taal zoeken...",
            openIsoButton: "XISO-bestand openen",
            emptyTitle: "Geen XISO-bestand geopend",
            emptySubtitle: "Selecteer een Xbox- of Xbox 360-schijfkopie (.iso / .xiso) in de Bestanden-app om bestanden te verkennen en uit te pakken.",
            searchFilesPlaceholder: "Bestanden zoeken in XISO...",
            backButton: "Terug",
            folderLabel: "Map",
            sectorLabel: "Sector",
            filesCountLabel: "bestanden",
            extractAllButton: "Alles uitpakken naar map (-x)",
            saveToFilesButton: "Bewaar in Bestanden",
            doneButton: "Sluiten",
            readingStatus: "XDVDFS-structuur lezen...",
            tabExtract: "XISO Uitpakken",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB Verkenner",
            usbEmptySubtitle: "Selecteer je Xbox-USB-stick om verborgen mappen (Content, games, DLC) te bekijken, naar XISO te converteren of bestanden te downloaden.",
            selectUsbFolderButton: "Selecteer Xbox USB / Map",
            changeFolderButton: "Wijzigen",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Maak XISO van deze map",
            downloadButton: "Download",
            downloadFolderButton: "Download map",
            openCreatedIsoButton: "Open XISO",
            savedOnIphoneLabel: "Opgeslagen op iPhone",
            emptyFolderLabel: "Lege map"
        )
    case "pl":
        return L10nStrings(
            settingsTitle: "Ustawienia",
            languageSectionTitle: "Język aplikacji",
            searchLanguagePlaceholder: "Szukaj języka...",
            openIsoButton: "Otwórz plik XISO",
            emptyTitle: "Nie otwarto pliku XISO",
            emptySubtitle: "Wybierz obraz płyty Xbox lub Xbox 360 (.iso / .xiso) z aplikacji Pliki, aby przeglądać i wyodrębniać pliki.",
            searchFilesPlaceholder: "Szukaj plików w XISO...",
            backButton: "Wstecz",
            folderLabel: "Folder",
            sectorLabel: "Sektor",
            filesCountLabel: "pliki",
            extractAllButton: "Wyodrębnij wszystko do folderu (-x)",
            saveToFilesButton: "Zapisz w Plikach",
            doneButton: "Zamknij",
            readingStatus: "Odczytywanie struktury XDVDFS...",
            tabExtract: "Wyodrębnij XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Eksplorator USB Xbox 360",
            usbEmptySubtitle: "Wybierz dysk USB sformatowany na Xbox, aby zobaczyć ukryte foldery (Content, gry, DLC), konwertować do XISO lub pobierać pliki.",
            selectUsbFolderButton: "Wybierz USB / Folder",
            changeFolderButton: "Zmień",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Utwórz XISO z folderu",
            downloadButton: "Pobierz",
            downloadFolderButton: "Pobierz folder",
            openCreatedIsoButton: "Otwórz XISO",
            savedOnIphoneLabel: "Zapisano na iPhone",
            emptyFolderLabel: "Pusty folder"
        )
    case "sv":
        return L10nStrings(
            settingsTitle: "Inställningar",
            languageSectionTitle: "Appspråk",
            searchLanguagePlaceholder: "Sök språk...",
            openIsoButton: "Öppna XISO-fil",
            emptyTitle: "Ingen XISO-fil öppen",
            emptySubtitle: "Välj en Xbox- eller Xbox 360-skivavbildning (.iso / .xiso) från Filer-appen för att bläddra och extrahera.",
            searchFilesPlaceholder: "Sök filer i XISO...",
            backButton: "Tillbaka",
            folderLabel: "Mapp",
            sectorLabel: "Sektor",
            filesCountLabel: "filer",
            extractAllButton: "Extrahera allt till mapp (-x)",
            saveToFilesButton: "Spara i Filer",
            doneButton: "Stäng",
            readingStatus: "Läser XDVDFS-struktur...",
            tabExtract: "Extrahera XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB-utforskare",
            usbEmptySubtitle: "Välj din Xbox-formaterade USB-enhet för att visa dolda mappar (Content, spel, DLC), konvertera till XISO eller ladda ner filer.",
            selectUsbFolderButton: "Välj Xbox USB / Mapp",
            changeFolderButton: "Ändra",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Gör mappen till XISO",
            downloadButton: "Ladda ner",
            downloadFolderButton: "Ladda ner mapp",
            openCreatedIsoButton: "Öppna XISO",
            savedOnIphoneLabel: "Sparad på iPhone",
            emptyFolderLabel: "Tom mapp"
        )
    case "uk":
        return L10nStrings(
            settingsTitle: "Налаштування",
            languageSectionTitle: "Мова додатку",
            searchLanguagePlaceholder: "Пошук мови...",
            openIsoButton: "Відкрити файл XISO",
            emptyTitle: "Файл XISO не відкрито",
            emptySubtitle: "Виберіть образ диска Xbox або Xbox 360 (.iso / .xiso) з додатку Файли для перегляду та розпакування.",
            searchFilesPlaceholder: "Пошук файлів у XISO...",
            backButton: "Назад",
            folderLabel: "Папка",
            sectorLabel: "Сектор",
            filesCountLabel: "файлів",
            extractAllButton: "Розпакувати все в папку (-x)",
            saveToFilesButton: "Зберегти у Файли",
            doneButton: "Закрити",
            readingStatus: "Читання структури XDVDFS...",
            tabExtract: "Розпакувати XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Провідник USB Xbox 360",
            usbEmptySubtitle: "Виберіть USB-накопичувач Xbox, щоб переглядати приховані папки (Content, ігри, DLC), створювати XISO або завантажувати файли.",
            selectUsbFolderButton: "Вибрати USB / Папку",
            changeFolderButton: "Змінити",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Створити XISO з папки",
            downloadButton: "Завантажити",
            downloadFolderButton: "Завантажити папку",
            openCreatedIsoButton: "Відкрити XISO",
            savedOnIphoneLabel: "Збережено на iPhone",
            emptyFolderLabel: "Порожня папка"
        )
    case "vi":
        return L10nStrings(
            settingsTitle: "Cài đặt",
            languageSectionTitle: "Ngôn ngữ ứng dụng",
            searchLanguagePlaceholder: "Tìm ngôn ngữ...",
            openIsoButton: "Mở tệp XISO",
            emptyTitle: "Chưa mở tệp XISO",
            emptySubtitle: "Chọn tệp ảnh đĩa Xbox hoặc Xbox 360 (.iso / .xiso) từ ứng dụng Tệp để duyệt và giải nén.",
            searchFilesPlaceholder: "Tìm tệp trong XISO...",
            backButton: "Quay lại",
            folderLabel: "Thư mục",
            sectorLabel: "Sector",
            filesCountLabel: "tệp",
            extractAllButton: "Giải nén tất cả vào thư mục (-x)",
            saveToFilesButton: "Lưu vào Tệp",
            doneButton: "Đóng",
            readingStatus: "Đang đọc cấu trúc XDVDFS...",
            tabExtract: "Giải nén XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Trình duyệt USB Xbox 360",
            usbEmptySubtitle: "Chọn USB Xbox để xem thư mục ẩn (Content, trò chơi, DLC), chuyển đổi sang XISO hoặc tải tệp về iPhone.",
            selectUsbFolderButton: "Chọn USB / Thư mục",
            changeFolderButton: "Đổi",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Tạo XISO từ thư mục",
            downloadButton: "Tải về",
            downloadFolderButton: "Tải thư mục",
            openCreatedIsoButton: "Mở XISO",
            savedOnIphoneLabel: "Đã lưu trên iPhone",
            emptyFolderLabel: "Thư mục trống"
        )
    case "th":
        return L10nStrings(
            settingsTitle: "การตั้งค่า",
            languageSectionTitle: "ภาษาของแอป",
            searchLanguagePlaceholder: "ค้นหาภาษา...",
            openIsoButton: "เปิดไฟล์ XISO",
            emptyTitle: "ยังไม่ได้เปิดไฟล์ XISO",
            emptySubtitle: "เลือกไฟล์อิมเมจแผ่น Xbox หรือ Xbox 360 (.iso / .xiso) จากแอปไฟล์เพื่อเรียกดูและแตกไฟล์",
            searchFilesPlaceholder: "ค้นหาไฟล์ใน XISO...",
            backButton: "ย้อนกลับ",
            folderLabel: "โฟลเดอร์",
            sectorLabel: "เซกเตอร์",
            filesCountLabel: "ไฟล์",
            extractAllButton: "แตกไฟล์ทั้งหมดลงโฟลเดอร์ (-x)",
            saveToFilesButton: "บันทึกไปยังไฟล์",
            doneButton: "ปิด",
            readingStatus: "กำลังอ่านโครงสร้าง XDVDFS...",
            tabExtract: "แตกไฟล์ XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "ตัวสำรวจ USB Xbox 360",
            usbEmptySubtitle: "เลือกแฟลชไดรฟ์ Xbox เพื่อดูโฟลเดอร์ที่ซ่อนอยู่ (Content, เกม, DLC), แปลงเป็น XISO หรือดาวน์โหลดไฟล์ลง iPhone",
            selectUsbFolderButton: "เลือก USB / โฟลเดอร์",
            changeFolderButton: "เปลี่ยน",
            convertToXisoButton: "XISO",
            createFromFolderButton: "สร้าง XISO จากโฟลเดอร์นี้",
            downloadButton: "ดาวน์โหลด",
            downloadFolderButton: "ดาวน์โหลดโฟลเดอร์",
            openCreatedIsoButton: "เปิด XISO",
            savedOnIphoneLabel: "บันทึกบน iPhone แล้ว",
            emptyFolderLabel: "โฟลเดอร์ว่าง"
        )
    case "id":
        return L10nStrings(
            settingsTitle: "Pengaturan",
            languageSectionTitle: "Bahasa Aplikasi",
            searchLanguagePlaceholder: "Cari bahasa...",
            openIsoButton: "Buka File XISO",
            emptyTitle: "Belum Ada File XISO",
            emptySubtitle: "Pilih image disk Xbox atau Xbox 360 (.iso / .xiso) dari aplikasi File untuk menelusuri dan mengekstrak.",
            searchFilesPlaceholder: "Cari file di XISO...",
            backButton: "Kembali",
            folderLabel: "Folder",
            sectorLabel: "Sektor",
            filesCountLabel: "file",
            extractAllButton: "Ekstrak Semua ke Folder (-x)",
            saveToFilesButton: "Simpan ke File",
            doneButton: "Tutup",
            readingStatus: "Membaca struktur XDVDFS...",
            tabExtract: "Ekstrak XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Penjelajah USB Xbox 360",
            usbEmptySubtitle: "Pilih flashdisk Xbox untuk melihat folder tersembunyi (Content, game, DLC), konversi ke XISO, atau unduh file ke iPhone.",
            selectUsbFolderButton: "Pilih USB / Folder",
            changeFolderButton: "Ubah",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Buat XISO dari Folder",
            downloadButton: "Unduh",
            downloadFolderButton: "Unduh Folder",
            openCreatedIsoButton: "Buka XISO",
            savedOnIphoneLabel: "Disimpan di iPhone",
            emptyFolderLabel: "Folder kosong"
        )
    case "cs":
        return L10nStrings(
            settingsTitle: "Nastavení",
            languageSectionTitle: "Jazyk aplikace",
            searchLanguagePlaceholder: "Hledat jazyk...",
            openIsoButton: "Otevřít soubor XISO",
            emptyTitle: "Není otevřen žádný XISO",
            emptySubtitle: "Vyberte obraz disku Xbox nebo Xbox 360 (.iso / .xiso) z aplikace Soubory pro procházení a extrakci.",
            searchFilesPlaceholder: "Hledat soubory v XISO...",
            backButton: "Zpět",
            folderLabel: "Složka",
            sectorLabel: "Sektor",
            filesCountLabel: "souborů",
            extractAllButton: "Extrahovat vše do složky (-x)",
            saveToFilesButton: "Uložit do Souborů",
            doneButton: "Zavřít",
            readingStatus: "Čtení struktury XDVDFS...",
            tabExtract: "Extrahovat XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Průzkumník USB Xbox 360",
            usbEmptySubtitle: "Vyberte USB disk z Xboxu pro zobrazení skrytých složek (Content, hry, DLC), převod na XISO nebo stažení souborů.",
            selectUsbFolderButton: "Vybrat USB / Složku",
            changeFolderButton: "Změnit",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Vytvořit XISO ze složky",
            downloadButton: "Stáhnout",
            downloadFolderButton: "Stáhnout složku",
            openCreatedIsoButton: "Otevřít XISO",
            savedOnIphoneLabel: "Uloženo v iPhonu",
            emptyFolderLabel: "Prázdná složka"
        )
    case "el":
        return L10nStrings(
            settingsTitle: "Ρυθμίσεις",
            languageSectionTitle: "Γλώσσα εφαρμογής",
            searchLanguagePlaceholder: "Αναζήτηση γλώσσας...",
            openIsoButton: "Άνοιγμα αρχείου XISO",
            emptyTitle: "Κανένα ανοιχτό XISO",
            emptySubtitle: "Επιλέξτε εικόνα δίσκου Xbox ή Xbox 360 (.iso / .xiso) από την εφαρμογή Αρχεία για περιήγηση και εξαγωγή.",
            searchFilesPlaceholder: "Αναζήτηση αρχείων...",
            backButton: "Πίσω",
            folderLabel: "Φάκελος",
            sectorLabel: "Τομέας",
            filesCountLabel: "αρχεία",
            extractAllButton: "Εξαγωγή όλων σε φάκελο (-x)",
            saveToFilesButton: "Αποθήκευση στα Αρχεία",
            doneButton: "Κλείσιμο",
            readingStatus: "Ανάγνωση δομής XDVDFS...",
            tabExtract: "Εξαγωγή XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Εξερεύνηση USB Xbox 360",
            usbEmptySubtitle: "Επιλέξτε το USB του Xbox για εμφάνιση κρυφών φακέλων (Content, παιχνίδια, DLC), μετατροπή σε XISO ή λήψη αρχείων.",
            selectUsbFolderButton: "Επιλογή USB / Φακέλου",
            changeFolderButton: "Αλλαγή",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Δημιουργία XISO φακέλου",
            downloadButton: "Λήψη",
            downloadFolderButton: "Λήψη φακέλου",
            openCreatedIsoButton: "Άνοιγμα XISO",
            savedOnIphoneLabel: "Αποθηκεύτηκε στο iPhone",
            emptyFolderLabel: "Κενός φάκελος"
        )
    case "ro":
        return L10nStrings(
            settingsTitle: "Setări",
            languageSectionTitle: "Limba aplicației",
            searchLanguagePlaceholder: "Căutare limbă...",
            openIsoButton: "Deschide fișier XISO",
            emptyTitle: "Niciun fișier XISO deschis",
            emptySubtitle: "Selectați o imagine de disc Xbox sau Xbox 360 (.iso / .xiso) din aplicația Fișiere pentru a explora și extrage.",
            searchFilesPlaceholder: "Caută fișiere în XISO...",
            backButton: "Înapoi",
            folderLabel: "Dosar",
            sectorLabel: "Sector",
            filesCountLabel: "fișiere",
            extractAllButton: "Extrage tot în dosar (-x)",
            saveToFilesButton: "Salvează în Fișiere",
            doneButton: "Închide",
            readingStatus: "Se citește structura XDVDFS...",
            tabExtract: "Extrage XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Explorator USB Xbox 360",
            usbEmptySubtitle: "Selectați stick-ul USB Xbox pentru a vedea folderele ascunse (Content, jocuri, DLC), converti în XISO sau descărca fișiere.",
            selectUsbFolderButton: "Selectează USB / Dosar",
            changeFolderButton: "Schimbă",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Creează XISO din dosar",
            downloadButton: "Descarcă",
            downloadFolderButton: "Descarcă dosar",
            openCreatedIsoButton: "Deschide XISO",
            savedOnIphoneLabel: "Salvat pe iPhone",
            emptyFolderLabel: "Dosar gol"
        )
    case "hu":
        return L10nStrings(
            settingsTitle: "Beállítások",
            languageSectionTitle: "Alkalmazás nyelve",
            searchLanguagePlaceholder: "Nyelv keresése...",
            openIsoButton: "XISO fájl megnyitása",
            emptyTitle: "Nincs megnyitott XISO",
            emptySubtitle: "Válassz Xbox vagy Xbox 360 lemezképet (.iso / .xiso) a Fájlok alkalmazásból a tallózáshoz és kibontáshoz.",
            searchFilesPlaceholder: "Fájlok keresése...",
            backButton: "Vissza",
            folderLabel: "Mappa",
            sectorLabel: "Szektor",
            filesCountLabel: "fájl",
            extractAllButton: "Összes kibontása mappába (-x)",
            saveToFilesButton: "Mentés a Fájlokba",
            doneButton: "Bezárás",
            readingStatus: "XDVDFS struktúra olvasása...",
            tabExtract: "XISO Kibontás",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB Intéző",
            usbEmptySubtitle: "Válaszd ki az Xbox USB meghajtót a rejtett mappák (Content, játékok, DLC) megtekintéséhez, XISO készítéséhez vagy fájlok letöltéséhez.",
            selectUsbFolderButton: "USB / Mappa kiválasztása",
            changeFolderButton: "Csere",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Mappa XISO készítése",
            downloadButton: "Letöltés",
            downloadFolderButton: "Mappa letöltése",
            openCreatedIsoButton: "XISO megnyitása",
            savedOnIphoneLabel: "iPhone-ra mentve",
            emptyFolderLabel: "Üres mappa"
        )
    default:
        return L10nStrings(
            settingsTitle: "Settings",
            languageSectionTitle: "Application Language",
            searchLanguagePlaceholder: "Search language...",
            openIsoButton: "Open XISO File",
            emptyTitle: "No XISO File Open",
            emptySubtitle: "Select an Xbox or Xbox 360 disc image (.iso / .xiso) from the iPhone Files app to browse and extract files.",
            searchFilesPlaceholder: "Search files in XISO...",
            backButton: "Back",
            folderLabel: "Folder",
            sectorLabel: "Sector",
            filesCountLabel: "files",
            extractAllButton: "Extract All to Folder (-x)",
            saveToFilesButton: "Save to Files",
            doneButton: "Close",
            readingStatus: "Reading XDVDFS structure...",
            tabExtract: "Extract XISO",
            tabUsbCreate: "Xbox 360 USB",
            usbEmptyTitle: "Xbox 360 USB Explorer",
            usbEmptySubtitle: "Select your Xbox-formatted USB drive to reveal hidden folders (Content, games, DLCs, updates), convert games to XISO, or download files/DLCs directly to iPhone.",
            selectUsbFolderButton: "Select Xbox USB / Folder",
            changeFolderButton: "Change",
            convertToXisoButton: "XISO",
            createFromFolderButton: "Make This Folder XISO",
            downloadButton: "Download",
            downloadFolderButton: "Download Folder",
            openCreatedIsoButton: "Open XISO",
            savedOnIphoneLabel: "Saved on iPhone",
            emptyFolderLabel: "Empty folder"
        )
    }
}

// MARK: - Models

enum MainAppTab: Int {
    case extract = 0
    case usbCreate = 1
}

struct XISOItem: Identifiable, Hashable {
    let id = UUID()
    let path: String
    let name: String
    let startSector: UInt32
    let sizeBytes: UInt32
    let isDirectory: Bool
    var parentPath: String {
        let comps = path.split(separator: "/")
        if comps.count <= 1 { return "/" }
        return "/" + comps.dropLast().joined(separator: "/")
    }
}

struct USBDirectoryItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let fullPath: String
    let displayTitle: String
    let titleID: String
    let categoryLabel: String
    let contentType: UInt32
    let sizeBytes: UInt64
    let isDirectory: Bool
    let isHidden: Bool
    let isGodDataDir: Bool
    let hasSiblingGodData: Bool
    let godDataPath: String
    let godChunkCount: UInt32

    var canConvertToXISO: Bool {
        isGodDataDir || hasSiblingGodData
    }

    var isDLCOrDownloadOnly: Bool {
        contentType == 0x00000002 ||
        contentType == 0x000B0000 ||
        contentType == 0x000D0000 ||
        contentType == 0x00000001 ||
        contentType == 0x00030000 ||
        contentType == 0x00020000 ||
        contentType == 0x00090000
    }
}

// MARK: - Native UIKit Document Picker, Exporter & Share Presenter (Exact EdgyiOS Pattern for Feather & LiveContainer)

final class NativeFilesPresenter: NSObject, UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
    static let shared = NativeFilesPresenter()

    private enum ActivePickerRequest {
        case openISO(onPick: (URL) -> Void, onError: (String) -> Void)
        case openZip(onPick: (URL) -> Void, onError: (String) -> Void)
        case openFolder(onPick: (URL) -> Void, onError: (String) -> Void)
        case exportFile(URL, onComplete: ((Bool) -> Void)?)

        var label: String {
            switch self {
            case .openISO: return "ISO"
            case .openZip: return "ZIP"
            case .openFolder: return "FOLDER"
            case .exportFile: return "EXPORT"
            }
        }
    }

    private var activeRequest: ActivePickerRequest?
    private weak var activePicker: UIDocumentPickerViewController?

    private func topViewController() -> UIViewController? {
        var keyWindow: UIWindow?
        for scene in UIApplication.shared.connectedScenes {
            guard scene.activationState == .foregroundActive,
                  let ws = scene as? UIWindowScene,
                  ws.session.role == .windowApplication else { continue }
            keyWindow = ws.windows.first(where: { $0.isKeyWindow && !$0.isHidden }) ?? ws.windows.first(where: { !$0.isHidden })
            if keyWindow != nil { break }
        }
        if keyWindow == nil {
            let fallbackScene = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first
            keyWindow = fallbackScene?.windows.first(where: { $0.isKeyWindow }) ?? fallbackScene?.windows.first
        }

        var top = keyWindow?.rootViewController
        while let presented = top?.presentedViewController, !presented.isBeingDismissed {
            top = presented
        }
        let winDesc = keyWindow.map { "\(Int($0.bounds.width))x\(Int($0.bounds.height)) key=\($0.isKeyWindow)" } ?? "nil"
        XISOLogger.shared.logSync("UIKIT_TOP_VC top=\(top.map { String(describing: type(of: $0)) } ?? "nil") win=\(winDesc)")
        return top
    }

    /// Scans "On My iPhone -> Extract-XISO" (Documents) for local .iso/.xiso files (instant zero-XPC selection like EdgyiOS)
    private func scanLocalDocumentsISOs() -> [URL] {
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return [] }
        let dirs = [docs, docs.appendingPathComponent("Imports", isDirectory: true)]
        var found: [URL] = []
        for dir in dirs {
            guard let items = try? fm.contentsOfDirectory(
                at: dir,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            ) else { continue }
            for item in items {
                let isDir = (try? item.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                if isDir { continue }
                let ext = item.pathExtension.lowercased()
                if ext == "iso" || ext == "xiso" {
                    found.append(item)
                }
            }
        }
        return found.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    /// Scans "On My iPhone -> Extract-XISO" (Documents) for user folders (e.g. copied Xbox 360 Content / game folders)
    private func scanLocalDocumentsFolders() -> [URL] {
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return [] }
        guard let items = try? fm.contentsOfDirectory(
            at: docs,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: []
        ) else { return [] }
        var found: [URL] = []
        for item in items {
            let name = item.lastPathComponent
            if name == "Imports" || name.hasPrefix(".") { continue }
            let isDir = (try? item.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                found.append(item)
            }
        }
        return found.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func presentSystemIsoPicker(from presenter: UIViewController, onPick: @escaping (URL) -> Void, onError: @escaping (String) -> Void) {
        // Exact EdgyiOS pattern: asCopy: true (instant APFS clone) works on Feather/SideStore with ANY cert without open-in-place XPC restrictions
        let types: [UTType] = [UTType.data, UTType.content, UTType.diskImage, UTType.archive]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        picker.shouldShowFileExtensions = true
        picker.modalPresentationStyle = .fullScreen
        picker.presentationController?.delegate = self

        self.activeRequest = .openISO(onPick: onPick, onError: onError)
        self.activePicker = picker

        XISOLogger.shared.logSync("UIKIT_PICKER_ISO presenting fullScreen (asCopy=true) via \(String(describing: type(of: presenter)))")
        presenter.present(picker, animated: true) {
            XISOLogger.shared.logSync("UIKIT_PICKER_ISO presented successfully")
        }
    }

    private func presentSystemFolderPicker(
        from presenter: UIViewController,
        onPick: @escaping (URL) -> Void,
        onError: @escaping (String) -> Void
    ) {
        // Use standard 1-arg UTType.folder initializer without mutating allowsMultipleSelection or overriding sheet delegate
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.folder])
        picker.delegate = self

        self.activeRequest = .openFolder(onPick: onPick, onError: onError)
        self.activePicker = picker

        XISOLogger.shared.logSync("UIKIT_PICKER_FOLDER presenting default sheet (types=[public.folder]) via \(String(describing: type(of: presenter)))")
        presenter.present(picker, animated: true) {
            XISOLogger.shared.logSync("UIKIT_PICKER_FOLDER presented successfully")
        }
    }

    /// Single-file .ZIP folder import (asCopy: true) — works 100% on Feather, LiveContainer & iOS 26/27 where folder open-in-place fails
    func presentOpenZipPicker(onPick: @escaping (URL) -> Void, onError: @escaping (String) -> Void) {
        DispatchQueue.main.async {
            if let existing = self.activePicker, !existing.isBeingDismissed, existing.presentingViewController != nil {
                XISOLogger.shared.logSync("UIKIT_PICKER_ZIP ignored: another document picker is already presented")
                return
            }
            guard let presenter = self.topViewController() else {
                XISOLogger.shared.logSync("UIKIT_PICKER_ZIP failed: no topViewController found")
                onError("Unable to open Files picker (no active window).")
                return
            }

            let types: [UTType] = [UTType.zip, UTType.archive, UTType.data]
            let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
            picker.delegate = self
            picker.allowsMultipleSelection = false
            picker.shouldShowFileExtensions = true
            picker.modalPresentationStyle = .fullScreen
            picker.presentationController?.delegate = self

            self.activeRequest = .openZip(onPick: onPick, onError: onError)
            self.activePicker = picker

            XISOLogger.shared.logSync("UIKIT_PICKER_ZIP presenting fullScreen (asCopy=true) via \(String(describing: type(of: presenter)))")
            presenter.present(picker, animated: true) {
                XISOLogger.shared.logSync("UIKIT_PICKER_ZIP presented successfully")
            }
        }
    }

    /// Jumps straight to "On My iPhone -> Extract-XISO" inside Apple's native Files app
    func openAppDocumentsInFilesApp() {
        DispatchQueue.main.async {
            guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
            let rawPath = docs.path
            let encoded = rawPath.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? rawPath
            if let filesURL = URL(string: "shareddocuments://\(encoded)") {
                XISOLogger.shared.logSync("OPEN_IN_FILES url=\(filesURL.absoluteString)")
                UIApplication.shared.open(filesURL, options: [:], completionHandler: nil)
            }
        }
    }

    func presentOpenIsoPicker(onPick: @escaping (URL) -> Void, onError: @escaping (String) -> Void) {
        DispatchQueue.main.async {
            if let existing = self.activePicker, !existing.isBeingDismissed, existing.presentingViewController != nil {
                XISOLogger.shared.logSync("UIKIT_PICKER_ISO ignored: another document picker is already presented")
                return
            }
            guard let presenter = self.topViewController() else {
                XISOLogger.shared.logSync("UIKIT_PICKER_ISO failed: no topViewController found")
                onError("Unable to open Files picker (no active window).")
                return
            }

            let localISOs = self.scanLocalDocumentsISOs()
            if !localISOs.isEmpty {
                let alert = UIAlertController(
                    title: "Extract-XISO",
                    message: "On My iPhone → Extract-XISO",
                    preferredStyle: .alert
                )
                for candidate in localISOs.prefix(8) {
                    alert.addAction(UIAlertAction(title: candidate.lastPathComponent, style: .default) { _ in
                        XISOLogger.shared.logSync("LOCAL_ISO_PICK selected=\(candidate.path)")
                        onPick(candidate)
                    })
                }
                alert.addAction(UIAlertAction(title: "iOS Files App...", style: .default) { _ in
                    if let p = self.topViewController() {
                        self.presentSystemIsoPicker(from: p, onPick: onPick, onError: onError)
                    }
                })
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                presenter.present(alert, animated: true)
                return
            }

            self.presentSystemIsoPicker(from: presenter, onPick: onPick, onError: onError)
        }
    }

    func presentOpenFolderPicker(onPick: @escaping (URL) -> Void, onError: @escaping (String) -> Void) {
        DispatchQueue.main.async {
            if let existing = self.activePicker, !existing.isBeingDismissed, existing.presentingViewController != nil {
                XISOLogger.shared.logSync("UIKIT_PICKER_FOLDER ignored: another document picker is already presented")
                return
            }
            guard let presenter = self.topViewController() else {
                XISOLogger.shared.logSync("UIKIT_PICKER_FOLDER failed: no topViewController found")
                onError("Unable to open folder picker (no active window).")
                return
            }

            let localFolders = self.scanLocalDocumentsFolders()
            if !localFolders.isEmpty {
                let alert = UIAlertController(
                    title: "Xbox USB / Folder",
                    message: "On My iPhone → Extract-XISO",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "iOS Files / USB Drive...", style: .default) { _ in
                    if let p = self.topViewController() {
                        self.presentSystemFolderPicker(from: p, onPick: onPick, onError: onError)
                    }
                })
                for folder in localFolders.prefix(6) {
                    alert.addAction(UIAlertAction(title: folder.lastPathComponent, style: .default) { _ in
                        XISOLogger.shared.logSync("LOCAL_FOLDER_PICK selected=\(folder.path)")
                        onPick(folder)
                    })
                }
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                presenter.present(alert, animated: true)
                return
            }

            self.presentSystemFolderPicker(from: presenter, onPick: onPick, onError: onError)
        }
    }

    /// Prepares a clean visible Content/0000000000000000 directory and opens iOS Save-to-Files so the user can save it straight onto their FAT32 USB drive.
    func presentCreateXboxContentFolder(onComplete: @escaping (Bool) -> Void) {
        DispatchQueue.main.async {
            let fm = FileManager.default
            let stagingRoot = fm.temporaryDirectory.appendingPathComponent("Xbox360USBTemplate", isDirectory: true)
            let contentDir = stagingRoot.appendingPathComponent("Content", isDirectory: true)
            let sharedDir = contentDir.appendingPathComponent("0000000000000000", isDirectory: true)

            do {
                if fm.fileExists(atPath: stagingRoot.path) {
                    try fm.removeItem(at: stagingRoot)
                }
                try fm.createDirectory(at: sharedDir, withIntermediateDirectories: true)
                XISOLogger.shared.logSync("USB_SETUP_TEMPLATE created \(sharedDir.path)")
            } catch {
                XISOLogger.shared.logSync("USB_SETUP_TEMPLATE error=\(error.localizedDescription)")
                onComplete(false)
                return
            }

            if let existing = self.activePicker, !existing.isBeingDismissed, existing.presentingViewController != nil {
                XISOLogger.shared.logSync("USB_SETUP_EXPORT ignored: another document picker is already presented")
                return
            }
            guard let presenter = self.topViewController() else {
                XISOLogger.shared.logSync("USB_SETUP_EXPORT failed: no topViewController found")
                onComplete(false)
                return
            }

            let picker = UIDocumentPickerViewController(forExporting: [contentDir], asCopy: true)
            picker.delegate = self
            picker.modalPresentationStyle = .fullScreen
            picker.presentationController?.delegate = self
            self.activeRequest = .exportFile(contentDir, onComplete: onComplete)
            self.activePicker = picker
            XISOLogger.shared.logSync("USB_SETUP_EXPORT presenting fullScreen for Content/0000000000000000")
            presenter.present(picker, animated: true) {
                XISOLogger.shared.logSync("USB_SETUP_EXPORT presented successfully")
            }
        }
    }

    func presentExport(url: URL) {
        DispatchQueue.main.async {
            XISOLogger.shared.logSync("EXPORT_PICKER presenting for: \(url.path)")
            guard let presenter = self.topViewController() else {
                XISOLogger.shared.logSync("EXPORT_PICKER failed: no topViewController found")
                return
            }
            let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
            picker.delegate = self
            picker.modalPresentationStyle = .fullScreen
            picker.presentationController?.delegate = self
            self.activeRequest = .exportFile(url, onComplete: nil)
            self.activePicker = picker
            presenter.present(picker, animated: true) {
                XISOLogger.shared.logSync("EXPORT_PICKER presented successfully")
            }
        }
    }

    func presentShare(url: URL) {
        DispatchQueue.main.async {
            XISOLogger.shared.logSync("SHARE_SHEET presenting for: \(url.path)")
            guard let presenter = self.topViewController() else {
                XISOLogger.shared.logSync("SHARE_SHEET failed: no topViewController found")
                return
            }
            let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            if let pop = vc.popoverPresentationController {
                pop.sourceView = presenter.view
                pop.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 1, height: 1)
            }
            presenter.present(vc, animated: true)
        }
    }

    /// Stabilizes an asCopy:true Inbox ISO URL into Documents/Imports using O(1) APFS move (exact EdgyiOS pattern)
    private func stabilizeImportedISO(_ url: URL) -> URL {
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return url }
        if url.path.hasPrefix(docs.path) {
            return url
        }
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }

        let importDir = docs.appendingPathComponent("Imports", isDirectory: true)
        try? fm.createDirectory(at: importDir, withIntermediateDirectories: true)
        let dest = importDir.appendingPathComponent(url.lastPathComponent)
        try? fm.removeItem(at: dest)
        do {
            try fm.moveItem(at: url, to: dest)
            XISOLogger.shared.logSync("ISO_IMPORT moved O(1) -> \(dest.path)")
            return dest
        } catch {
            XISOLogger.shared.logSync("ISO_IMPORT move fallback err=\(error.localizedDescription), using direct URL")
            return url
        }
    }

    private func handlePickedURLs(_ urls: [URL], source: String) {
        let req = self.activeRequest
        let tag = req?.label ?? "NONE"
        XISOLogger.shared.logSync("UIKIT_PICKER[\(tag)] \(source) count=\(urls.count) urls=\(urls.map { $0.absoluteString })")
        self.activeRequest = nil
        self.activePicker = nil

        guard let request = req else { return }
        switch request {
        case .openISO(let onPick, _):
            if let first = urls.first {
                let stabilized = self.stabilizeImportedISO(first)
                DispatchQueue.main.async {
                    onPick(stabilized)
                }
            }
        case .openZip(let onPick, _):
            if let first = urls.first {
                let stabilized = self.stabilizeImportedZip(first)
                DispatchQueue.main.async {
                    onPick(stabilized)
                }
            }
        case .openFolder(let onPick, _):
            if let first = urls.first {
                DispatchQueue.main.async {
                    onPick(first)
                }
            }
        case .exportFile(_, let onComplete):
            DispatchQueue.main.async {
                onComplete?(true)
            }
        }
    }

    private func stabilizeImportedZip(_ url: URL) -> URL {
        let fm = FileManager.default
        let zipStaging = fm.temporaryDirectory.appendingPathComponent("ZipImport", isDirectory: true)
        try? fm.createDirectory(at: zipStaging, withIntermediateDirectories: true)
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        let dest = zipStaging.appendingPathComponent(url.lastPathComponent)
        try? fm.removeItem(at: dest)
        do {
            try fm.moveItem(at: url, to: dest)
            XISOLogger.shared.logSync("ZIP_IMPORT moved O(1) -> \(dest.path)")
            return dest
        } catch {
            do {
                try fm.copyItem(at: url, to: dest)
                XISOLogger.shared.logSync("ZIP_IMPORT copied -> \(dest.path)")
                return dest
            } catch {
                XISOLogger.shared.logSync("ZIP_IMPORT direct fallback err=\(error.localizedDescription)")
                return url
            }
        }
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        handlePickedURLs(urls, source: "didPickDocumentsAt")
    }

    // Legacy delegate fallback for LiveContainer Legacy File Picker hooks
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentAt url: URL) {
        handlePickedURLs([url], source: "didPickDocumentAt")
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        let req = activeRequest
        let tag = req?.label ?? "NONE"
        XISOLogger.shared.logSync("UIKIT_PICKER[\(tag)] cancelled by user")
        activeRequest = nil
        activePicker = nil
        if case .exportFile(_, let onComplete) = req {
            DispatchQueue.main.async { onComplete?(false) }
        }
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        let req = activeRequest
        let tag = req?.label ?? "NONE"
        XISOLogger.shared.logSync("UIKIT_PICKER[\(tag)] presentationControllerDidDismiss")
        activeRequest = nil
        activePicker = nil
        if case .exportFile(_, let onComplete) = req {
            DispatchQueue.main.async { onComplete?(false) }
        }
    }
}

// MARK: - C Progress Bridge

private var activeProgressBridge: ((String, UInt32, UInt32) -> Void)?
private var activeGodProgressBridge: ((String, UInt32, UInt32, UInt64, UInt64) -> Void)?

private let cProgressCallback: xiso_progress_cb = { currentFilePtr, processed, total, _ in
    let fileStr = currentFilePtr != nil ? String(cString: currentFilePtr!) : ""
    DispatchQueue.main.async {
        activeProgressBridge?(fileStr, processed, total)
    }
}

private let cGodProgressCallback: xiso_god_progress_cb = { chunkPtr, idx, totalChunks, bytesDone, totalBytes, _ in
    let chunkStr = chunkPtr != nil ? String(cString: chunkPtr!) : ""
    DispatchQueue.main.async {
        activeGodProgressBridge?(chunkStr, idx, totalChunks, bytesDone, totalBytes)
    }
}

// MARK: - ViewModel

final class XISOViewModel: ObservableObject {
    // Extract / Browse ISO State
    @Published var isoURL: URL?
    @Published var titleName: String = ""
    @Published var titleID: String = ""
    @Published var partitionOffset: UInt64 = 0
    @Published var totalFiles: UInt32 = 0
    @Published var totalDirs: UInt32 = 0
    @Published var totalBytes: UInt64 = 0
    @Published var items: [XISOItem] = []
    @Published var currentDirectory: String = "/"
    @Published var searchQuery: String = ""
    @Published var patchXbe: Bool = true

    @Published var isLoadingISO: Bool = false
    @Published var isExtracting: Bool = false
    @Published var progressCurrentFile: String = ""
    @Published var progressProcessed: UInt32 = 0
    @Published var progressTotal: UInt32 = 0

    @Published var statusMessage: String = ""
    @Published var errorMessage: String = ""

    @Published var exportURL: URL?

    // Xbox 360 USB Directory Explorer State (Instant Single-Level Browsing, Zero Loop!)
    @Published var usbRootPath: String?
    @Published var usbDriveLabel: String = ""
    @Published var currentUSBPath: String = ""
    @Published var usbItems: [USBDirectoryItem] = []
    @Published var isListingUSB: Bool = false
    @Published var isUSBTaskBusy: Bool = false
    @Published var usbTaskLabel: String = ""
    @Published var usbTaskProcessed: UInt32 = 0
    @Published var usbTaskTotal: UInt32 = 0
    @Published var usbBytesProcessed: UInt64 = 0
    @Published var usbTotalBytes: UInt64 = 0
    @Published var usbTaskIsCancellable: Bool = false
    @Published var lastUSBSavedURL: URL?
    @Published var lastUSBSavedIsISO: Bool = false
    @Published var lastGodValidationSummary: String = ""
    @Published var lastConvertedGodSourceDir: String?
    @Published var lastConvertedGodHeaderPath: String?
    @Published var usbStatusMessage: String = ""
    @Published var localDocumentsFolders: [LocalDocumentsFolder] = []

    private var securityScopedURL: URL?
    private var hasSecurityScope: Bool = false

    private var usbSecurityScopedURL: URL?
    private var hasUSBSecurityScope: Bool = false
    private var lastPickedUSBPath: String = ""
    private var lastPickedUSBDate: Date = .distantPast

    func exportCurrentFileToFiles() {
        guard let url = exportURL else { return }
        NativeFilesPresenter.shared.presentExport(url: url)
    }

    func shareCurrentFile() {
        guard let url = exportURL else { return }
        NativeFilesPresenter.shared.presentShare(url: url)
    }

    deinit {
        releaseSecurityScope()
        releaseUSBSecurityScope()
    }

    private func releaseSecurityScope() {
        if hasSecurityScope, let prev = securityScopedURL {
            prev.stopAccessingSecurityScopedResource()
        }
        hasSecurityScope = false
        securityScopedURL = nil
    }

    private func releaseUSBSecurityScope() {
        if hasUSBSecurityScope, let prev = usbSecurityScopedURL {
            prev.stopAccessingSecurityScopedResource()
        }
        hasUSBSecurityScope = false
        usbSecurityScopedURL = nil
    }

    var visibleItems: [XISOItem] {
        let filtered = items.filter { item in
            if !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty {
                return item.name.localizedCaseInsensitiveContains(searchQuery)
            }
            return item.parentPath == currentDirectory
        }
        return filtered.sorted { a, b in
            if a.isDirectory != b.isDirectory {
                return a.isDirectory && !b.isDirectory
            }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
    }

    var usbRelativePathDisplay: String {
        guard let root = usbRootPath else { return "/" }
        if currentUSBPath == root { return "/" }
        if currentUSBPath.hasPrefix(root) {
            let suffix = String(currentUSBPath.dropFirst(root.count))
            return suffix.isEmpty ? "/" : suffix
        }
        return currentUSBPath
    }

    var canGoUpInUSB: Bool {
        guard let root = usbRootPath else { return false }
        return currentUSBPath != root && currentUSBPath.count > root.count
    }

    /// True if the currently opened USB folder directly contains Data0000 (SVOD chunks)
    var currentUSBFolderHasData0000: Bool {
        usbItems.contains { !$0.isDirectory && $0.name.lowercased() == "data0000" }
    }

    /// True if user is inside a folder that should NOT be turned into XISO (e.g. DLC 00000002, TU 000B0000, root, Content)
    var currentUSBFolderIsDLCOrSystem: Bool {
        let base = URL(fileURLWithPath: currentUSBPath).lastPathComponent.lowercased()
        let blocked: Set<String> = [
            "content", "xbox360", "0000000000000000",
            "00000002", "000b0000", "000d0000", "00000001", "00030000", "00020000", "00090000"
        ]
        if currentUSBPath == usbRootPath { return true }
        return blocked.contains(base)
    }

    // MARK: - ISO Reading / Extraction

    func loadISO(from url: URL, readingLabel: String) {
        XISOLogger.shared.logSync("ISO_LOAD start url=\(url.absoluteString) path=\(url.path)")
        releaseSecurityScope()
        let accessed = url.startAccessingSecurityScopedResource()
        XISOLogger.shared.log("ISO_LOAD startAccessingSecurityScopedResource=\(accessed)")
        self.securityScopedURL = url
        self.hasSecurityScope = accessed

        self.errorMessage = ""
        self.statusMessage = "\(readingLabel) (\(url.lastPathComponent))"
        self.isLoadingISO = true

        DispatchQueue.global(qos: .userInitiated).async {
            var resolvedPath = url.path

            if fopen(resolvedPath, "rb") == nil {
                let errNo = Darwin.errno
                XISOLogger.shared.log("ISO_LOAD direct fopen failed errno=\(errNo) (\(String(cString: Darwin.strerror(errNo)))), trying NSFileCoordinator...")
                var coordError: NSError?
                NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &coordError) { newURL in
                    resolvedPath = newURL.path
                }
                XISOLogger.shared.log("ISO_LOAD coordinated path=\(resolvedPath) coordError=\(coordError?.localizedDescription ?? "none")")
            }

            var info = xiso_volume_info_t()
            let maxNodes: UInt32 = 32768
            let rawNodes = UnsafeMutablePointer<xiso_node_t>.allocate(capacity: Int(maxNodes))
            defer { rawNodes.deallocate() }

            var count: UInt32 = 0
            let result = xiso_inspect_image(resolvedPath, &info, rawNodes, maxNodes, &count)
            XISOLogger.shared.log("ISO_LOAD xiso_inspect_image rc=\(result) nodes=\(count) offset=0x\(String(info.partition_offset, radix: 16))")

            if result != 0 {
                DispatchQueue.main.async {
                    self.isLoadingISO = false
                    self.errorMessage = "XDVDFS signature (MICROSOFT*XBOX*MEDIA) not found in \(url.lastPathComponent) (code \(result))."
                    self.statusMessage = ""
                }
                return
            }

            let parsedTitle = withUnsafePointer(to: &info.title_name) {
                $0.withMemoryRebound(to: CChar.self, capacity: 64) { String(cString: $0) }
            }
            let parsedID = withUnsafePointer(to: &info.title_id) {
                $0.withMemoryRebound(to: CChar.self, capacity: 16) { String(cString: $0) }
            }

            var parsedItems: [XISOItem] = []
            parsedItems.reserveCapacity(Int(count))
            for i in 0..<Int(count) {
                var n = rawNodes[i]
                let pathStr = withUnsafePointer(to: &n.path) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 512) { String(cString: $0) }
                }
                let nameStr = withUnsafePointer(to: &n.name) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) }
                }
                parsedItems.append(
                    XISOItem(
                        path: pathStr,
                        name: nameStr,
                        startSector: n.start_sector,
                        sizeBytes: n.size_bytes,
                        isDirectory: n.is_directory
                    )
                )
            }

            DispatchQueue.main.async {
                self.isLoadingISO = false
                self.isoURL = URL(fileURLWithPath: resolvedPath)
                self.partitionOffset = info.partition_offset
                self.totalFiles = info.total_files
                self.totalDirs = info.total_dirs
                self.totalBytes = info.total_bytes
                self.titleName = parsedTitle.isEmpty ? url.deletingPathExtension().lastPathComponent : parsedTitle
                self.titleID = parsedID
                self.items = parsedItems
                self.currentDirectory = "/"
                self.statusMessage = "\(info.total_files) files · Offset 0x\(String(info.partition_offset, radix: 16, uppercase: true))"
            }
        }
    }

    func extractSingle(_ item: XISOItem) {
        guard let isoURL = isoURL, !isExtracting else { return }
        isExtracting = true
        errorMessage = ""
        progressCurrentFile = item.name
        progressProcessed = 0
        progressTotal = 1

        let outURL = FileManager.default.temporaryDirectory.appendingPathComponent(item.name)
        try? FileManager.default.removeItem(at: outURL)

        let patch = patchXbe && item.name.lowercased().hasSuffix(".xbe")
        let partOffset = self.partitionOffset

        DispatchQueue.global(qos: .userInitiated).async {
            let res = xiso_extract_single_file(
                isoURL.path,
                partOffset,
                item.startSector,
                item.sizeBytes,
                outURL.path,
                patch
            )
            DispatchQueue.main.async {
                self.isExtracting = false
                if res == 0 {
                    self.exportURL = outURL
                    self.statusMessage = item.name
                    NativeFilesPresenter.shared.presentExport(url: outURL)
                } else {
                    self.errorMessage = "Error extracting \(item.name) (\(res))."
                }
            }
        }
    }

    func extractAllToFolder() {
        guard let isoURL = isoURL, !isExtracting else { return }
        isExtracting = true
        errorMessage = ""
        progressProcessed = 0
        progressTotal = totalFiles
        progressCurrentFile = "..."

        let baseName = isoURL.deletingPathExtension().lastPathComponent
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destURL = docsDir.appendingPathComponent(baseName)
        try? FileManager.default.removeItem(at: destURL)
        let patch = patchXbe

        activeProgressBridge = { [weak self] file, proc, tot in
            self?.progressCurrentFile = file
            self?.progressProcessed = proc
            self?.progressTotal = tot
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let res = xiso_extract_all(isoURL.path, destURL.path, patch, cProgressCallback, nil)
            DispatchQueue.main.async {
                activeProgressBridge = nil
                self.isExtracting = false
                if res == 0 {
                    self.exportURL = destURL
                    self.statusMessage = "Documents/\(baseName)"
                    NativeFilesPresenter.shared.presentExport(url: destURL)
                } else {
                    self.errorMessage = "Extraction error (\(res))."
                }
            }
        }
    }

    // MARK: - Xbox 360 USB Directory Explorer (Instant Single-Level, Resilient Fallback + Full Diagnostic Log)

    func openXboxUSBRoot(at url: URL) {
        let rawPath = url.path
        let now = Date()
        if rawPath == lastPickedUSBPath && now.timeIntervalSince(lastPickedUSBDate) < 1.5 {
            XISOLogger.shared.log("USB_OPEN duplicate callback suppressed (<1.5s) path=\(rawPath)")
            return
        }
        lastPickedUSBPath = rawPath
        lastPickedUSBDate = now

        XISOLogger.shared.logSync("USB_OPEN start url=\(url.absoluteString)")
        XISOLogger.shared.log("USB_OPEN path=\(rawPath) isFileURL=\(url.isFileURL) hasDirectoryPath=\(url.hasDirectoryPath) lastComponent=\(url.lastPathComponent)")

        releaseUSBSecurityScope()
        let accessed = url.startAccessingSecurityScopedResource()
        XISOLogger.shared.logSync("USB_OPEN startAccessingSecurityScopedResource=\(accessed)")
        self.usbSecurityScopedURL = url
        self.hasUSBSecurityScope = accessed

        do {
            let bm = try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
            XISOLogger.shared.log("USB_OPEN minimalBookmark bytes=\(bm.count)")
        } catch {
            XISOLogger.shared.log("USB_OPEN minimalBookmark error=\(error.localizedDescription)")
        }

        self.errorMessage = ""
        self.usbStatusMessage = ""
        self.lastUSBSavedURL = nil
        self.usbRootPath = rawPath
        self.currentUSBPath = rawPath
        self.usbDriveLabel = url.lastPathComponent

        // Read optional Xbox 360 name.txt ("Periferica USB") & list root level immediately
        DispatchQueue.global(qos: .userInitiated).async {
            var labelBuf = [CChar](repeating: 0, count: 128)
            var resolvedLabel = url.lastPathComponent
            let labelRc = xiso_read_usb_label(rawPath, &labelBuf, labelBuf.count)
            if labelRc == 0 {
                let txt = String(cString: labelBuf).trimmingCharacters(in: .whitespacesAndNewlines)
                XISOLogger.shared.log("USB_LABEL decoded='\(txt)' rc=0")
                if !txt.isEmpty {
                    resolvedLabel = "\(txt) (\(url.lastPathComponent))"
                }
            } else {
                XISOLogger.shared.log("USB_LABEL not found or unreadable rc=\(labelRc)")
            }
            DispatchQueue.main.async {
                self.usbDriveLabel = resolvedLabel
            }
            self.loadUSBDirectoryOnBackground(rawPath, urlHint: url)
        }
    }

    func navigateUSB(to path: String) {
        XISOLogger.shared.log("USB_NAVIGATE -> \(path)")
        self.currentUSBPath = path
        self.errorMessage = ""
        DispatchQueue.global(qos: .userInitiated).async {
            self.loadUSBDirectoryOnBackground(path, urlHint: URL(fileURLWithPath: path, isDirectory: true))
        }
    }

    func navigateUSBUp() {
        guard canGoUpInUSB, let root = usbRootPath else { return }
        let parent = URL(fileURLWithPath: currentUSBPath).deletingLastPathComponent().path
        let target = parent.count < root.count ? root : parent
        XISOLogger.shared.log("USB_NAVIGATE_UP -> \(target)")
        navigateUSB(to: target)
    }

    private func parseCUSBItems(from path: String) -> (rc: Int32, posixErrno: Int32, items: [USBDirectoryItem]) {
        let maxItems: UInt32 = 2048
        let rawItems = UnsafeMutablePointer<xiso_usb_item_t>.allocate(capacity: Int(maxItems))
        defer { rawItems.deallocate() }
        var count: UInt32 = 0

        let rc = xiso_list_usb_directory(path, rawItems, maxItems, &count)
        let lastErr = xiso_get_last_errno()
        var parsed: [USBDirectoryItem] = []

        if rc == 0 {
            parsed.reserveCapacity(Int(count))
            for i in 0..<Int(count) {
                var r = rawItems[i]
                let nameStr = withUnsafePointer(to: &r.name) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) }
                }
                let fullPathStr = withUnsafePointer(to: &r.full_path) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 1024) { String(cString: $0) }
                }
                let dispTitle = withUnsafePointer(to: &r.display_title) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 128) { String(cString: $0) }
                }
                let tid = withUnsafePointer(to: &r.title_id) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 16) { String(cString: $0) }
                }
                let cat = withUnsafePointer(to: &r.category_label) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 64) { String(cString: $0) }
                }
                let godPath = withUnsafePointer(to: &r.god_data_path) {
                    $0.withMemoryRebound(to: CChar.self, capacity: 1024) { String(cString: $0) }
                }
                parsed.append(
                    USBDirectoryItem(
                        name: nameStr,
                        fullPath: fullPathStr,
                        displayTitle: dispTitle,
                        titleID: tid,
                        categoryLabel: cat,
                        contentType: r.content_type,
                        sizeBytes: r.size_bytes,
                        isDirectory: r.is_directory,
                        isHidden: r.is_hidden,
                        isGodDataDir: r.is_god_data_dir,
                        hasSiblingGodData: r.has_sibling_god_data,
                        godDataPath: godPath,
                        godChunkCount: r.god_chunk_count
                    )
                )
            }
        }
        return (rc, lastErr, parsed)
    }

    private func listViaFileManager(url: URL) -> [USBDirectoryItem]? {
        let fm = FileManager.default
        do {
            // Empty options: DO NOT skip hidden files (reveals FAT32 hidden Content/ folder!)
            let urls = try fm.contentsOfDirectory(
                at: url,
                includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .isHiddenKey],
                options: []
            )
            XISOLogger.shared.log("USB_FM contentsOfDirectory succeeded count=\(urls.count) at \(url.path)")
            var out: [USBDirectoryItem] = []
            for child in urls {
                let name = child.lastPathComponent
                if name == ".DS_Store" || name.hasPrefix("._") || name == ".Spotlight-V100" || name == ".Trashes" || name == ".fseventsd" {
                    continue
                }
                let vals = try? child.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey, .isHiddenKey])
                let isDir = vals?.isDirectory ?? false
                let fsize = UInt64(max(0, vals?.fileSize ?? 0))
                let isHidden = vals?.isHidden ?? name.hasPrefix(".")
                XISOLogger.shared.log("  FM_ITEM name='\(name)' dir=\(isDir) hidden=\(isHidden) size=\(fsize)")
                out.append(
                    USBDirectoryItem(
                        name: name,
                        fullPath: child.path,
                        displayTitle: "",
                        titleID: "",
                        categoryLabel: name.caseInsensitiveCompare("Content") == .orderedSame ? "Xbox 360 Content" : "",
                        contentType: 0,
                        sizeBytes: fsize,
                        isDirectory: isDir,
                        isHidden: isHidden,
                        isGodDataDir: false,
                        hasSiblingGodData: false,
                        godDataPath: "",
                        godChunkCount: 0
                    )
                )
            }
            return out.sorted { a, b in
                if a.isDirectory != b.isDirectory { return a.isDirectory && !b.isDirectory }
                if a.name.caseInsensitiveCompare("Content") == .orderedSame { return true }
                if b.name.caseInsensitiveCompare("Content") == .orderedSame { return false }
                return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
            }
        } catch {
            XISOLogger.shared.log("USB_FM contentsOfDirectory FAILED err=\(error.localizedDescription)")
            return nil
        }
    }

    private func loadUSBDirectoryOnBackground(_ path: String, urlHint: URL) {
        DispatchQueue.main.async {
            self.isListingUSB = true
        }

        XISOLogger.shared.logSync("USB_LIST start path=\(path)")

        // Tier 1: Fast POSIX opendir() + stat() + hidden Content/Xbox360 probes
        let res = parseCUSBItems(from: path)
        if res.rc == 0 {
            XISOLogger.shared.log("USB_LIST POSIX ok count=\(res.items.count)")
            for item in res.items {
                XISOLogger.shared.log("  POSIX_ITEM name='\(item.name)' dir=\(item.isDirectory) hidden=\(item.isHidden) size=\(item.sizeBytes) cat='\(item.categoryLabel)' title='\(item.displayTitle)' xiso=\(item.canConvertToXISO)")
            }
        } else {
            let errStr = String(cString: Darwin.strerror(res.posixErrno))
            XISOLogger.shared.logSync("USB_LIST POSIX FAILED rc=\(res.rc) errno=\(res.posixErrno) (\(errStr))")
        }

        // Diagnostic probe for hidden Content/ & Xbox360/ via FileManager & POSIX stat
        let fm = FileManager.default
        for probe in ["Content", "CONTENT", "Xbox360"] {
            let p = (path as NSString).appendingPathComponent(probe)
            var isDir: ObjCBool = false
            let exists = fm.fileExists(atPath: p, isDirectory: &isDir)
            var stIsDir: Bool = false
            var stErr: Int32 = 0
            let stRc = xiso_probe_path(p, &stIsDir, &stErr)
            XISOLogger.shared.log("USB_PROBE '\(probe)' fmExists=\(exists)(dir=\(isDir.boolValue)) statRc=\(stRc)(dir=\(stIsDir),errno=\(stErr))")
        }

        // Tier 2: Cross-check / Fallback via Swift FileManager (empty options -> includes hidden items)
        var finalItems = res.items
        var finalError = ""

        if res.rc != 0 {
            if let fmItems = listViaFileManager(url: urlHint) {
                finalItems = fmItems
                XISOLogger.shared.log("USB_LIST recovered via FileManager count=\(fmItems.count)")
            } else {
                // Tier 3: Single non-recursive NSFileCoordinator attempt ONLY when both POSIX and FileManager failed
                XISOLogger.shared.logSync("USB_LIST both POSIX & FM failed -> trying single NSFileCoordinator...")
                var coordError: NSError?
                var coordPath: String?
                NSFileCoordinator().coordinate(readingItemAt: urlHint, options: .withoutChanges, error: &coordError) { newURL in
                    coordPath = newURL.path
                }
                XISOLogger.shared.logSync("USB_LIST NSFileCoordinator finished coordPath=\(coordPath ?? "nil") err=\(coordError?.localizedDescription ?? "none")")

                if let cp = coordPath {
                    let retryRes = parseCUSBItems(from: cp)
                    if retryRes.rc == 0 {
                        finalItems = retryRes.items
                        XISOLogger.shared.log("USB_LIST recovered after NSFileCoordinator count=\(retryRes.items.count)")
                    } else if let fmRetry = listViaFileManager(url: URL(fileURLWithPath: cp, isDirectory: true)) {
                        finalItems = fmRetry
                        XISOLogger.shared.log("USB_LIST recovered via FM after NSFileCoordinator count=\(fmRetry.count)")
                    } else {
                        let errStr = String(cString: Darwin.strerror(retryRes.posixErrno))
                        finalError = "Cannot open USB folder \(urlHint.lastPathComponent) (POSIX errno \(retryRes.posixErrno): \(errStr)). See ExtractXISO_log.txt."
                    }
                } else {
                    let errStr = String(cString: Darwin.strerror(res.posixErrno))
                    finalError = "Cannot open USB folder \(urlHint.lastPathComponent) (POSIX errno \(res.posixErrno): \(errStr)). See ExtractXISO_log.txt."
                }
            }
        } else if !res.items.contains(where: { $0.name.caseInsensitiveCompare("Content") == .orderedSame }) {
            // Even when POSIX succeeded, check if FileManager sees additional entries (e.g. FileProvider virtual items)
            if let fmItems = listViaFileManager(url: urlHint), fmItems.count > res.items.count {
                let existingNames = Set(res.items.map { $0.name.lowercased() })
                for extra in fmItems where !existingNames.contains(extra.name.lowercased()) {
                    finalItems.append(extra)
                }
                XISOLogger.shared.log("USB_LIST merged extra FileManager items -> total=\(finalItems.count)")
            }
        }

        DispatchQueue.main.async {
            self.isListingUSB = false
            if !finalError.isEmpty {
                self.errorMessage = finalError
                self.usbItems = []
            } else {
                self.usbItems = finalItems
            }
        }
    }

    func cancelActiveUSBTask() {
        XISOLogger.shared.logSync("USB_TASK_CANCEL requested by user")
        xiso_cancel_active_task()
    }

    func deleteLastConvertedGodSource(deletedStatus: String) {
        guard let dataDir = lastConvertedGodSourceDir else { return }
        let headerPath = lastConvertedGodHeaderPath
        let fm = FileManager.default
        var deletedCount = 0
        do {
            if fm.fileExists(atPath: dataDir) {
                try fm.removeItem(atPath: dataDir)
                deletedCount += 1
            }
            if let hdr = headerPath, fm.fileExists(atPath: hdr) {
                try? fm.removeItem(atPath: hdr)
                deletedCount += 1
            }
            XISOLogger.shared.logSync("USB_GOD_CLEANUP deleted=\(deletedCount) dataDir=\(dataDir) hdr=\(headerPath ?? "none")")
            lastConvertedGodSourceDir = nil
            lastConvertedGodHeaderPath = nil
            usbStatusMessage = deletedStatus
            if currentUSBPath == dataDir || currentUSBPath.hasPrefix(dataDir + "/") {
                if canGoUpInUSB {
                    navigateUSBUp()
                } else {
                    navigateUSB(to: currentUSBPath)
                }
            } else if !currentUSBPath.isEmpty {
                navigateUSB(to: currentUSBPath)
            }
            refreshLocalDocumentsFolders()
        } catch {
            XISOLogger.shared.logSync("USB_GOD_CLEANUP ERROR=\(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }
    }

    // Convert a specific Xbox 360 GOD (.data/Data0000...) folder into a pure, rebased, validated XISO on iPhone
    func convertGodDirToXISO(
        dataDirPath: String,
        suggestedTitle: String,
        chunkCount: UInt32,
        savedLabel: String,
        cancelledLabel: String = "Conversion cancelled.",
        validBadge: String = "Valid XISO"
    ) {
        guard !isUSBTaskBusy else { return }
        isUSBTaskBusy = true
        usbTaskIsCancellable = true
        errorMessage = ""
        usbStatusMessage = ""
        lastUSBSavedURL = nil
        lastGodValidationSummary = ""
        lastConvertedGodSourceDir = nil
        lastConvertedGodHeaderPath = nil
        usbTaskLabel = "Data0000"
        usbTaskProcessed = 0
        usbTaskTotal = max(1, chunkCount)
        usbBytesProcessed = 0
        usbTotalBytes = 0

        let safeBase = Self.sanitizeFilename(suggestedTitle.isEmpty ? "Xbox360Game" : suggestedTitle)
        let fileName = "\(safeBase).xiso.iso"
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destURL = docsDir.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: destURL)

        var siblingHeader: String? = nil
        if dataDirPath.lowercased().hasSuffix(".data") {
            let candidate = String(dataDirPath.dropLast(5))
            if FileManager.default.fileExists(atPath: candidate) {
                siblingHeader = candidate
            }
        }

        xiso_reset_cancel_flag()
        activeGodProgressBridge = { [weak self] chunkName, proc, tot, bytesDone, totalBytes in
            self?.usbTaskLabel = chunkName
            self?.usbTaskProcessed = proc
            self?.usbTaskTotal = max(1, tot)
            self?.usbBytesProcessed = bytesDone
            self?.usbTotalBytes = totalBytes
        }

        DispatchQueue.global(qos: .userInitiated).async {
            XISOLogger.shared.logSync("USB_GOD_TO_XISO start src=\(dataDirPath) dst=\(destURL.path)")
            var godResult = xiso_god_result_t()
            let res = xiso_convert_god_to_iso_ex(dataDirPath, destURL.path, cGodProgressCallback, nil, &godResult)
            let diagStr: String = withUnsafePointer(to: godResult.diag_summary) { ptr in
                ptr.withMemoryRebound(to: CChar.self, capacity: 512) { String(cString: $0) }
            }
            XISOLogger.shared.logSync("USB_GOD_TO_XISO done rc=\(res) \(diagStr)")

            DispatchQueue.main.async {
                activeGodProgressBridge = nil
                self.isUSBTaskBusy = false
                self.usbTaskIsCancellable = false
                if res == 0 {
                    self.lastUSBSavedURL = destURL
                    self.lastUSBSavedIsISO = true
                    self.exportURL = destURL
                    self.lastConvertedGodSourceDir = dataDirPath
                    self.lastConvertedGodHeaderPath = siblingHeader
                    let xexPart = godResult.found_default_xex ? " · default.xex" : ""
                    self.lastGodValidationSummary = "\(validBadge) · \(godResult.validated_total_files) files\(xexPart)"
                    self.usbStatusMessage = "\(savedLabel): Extract-XISO/\(fileName)"
                    self.refreshLocalDocumentsFolders()
                } else if res == -99 {
                    self.usbStatusMessage = cancelledLabel
                } else {
                    let detail: String
                    if res == -10 {
                        detail = "MICROSOFT*XBOX*MEDIA signature not found (code -10)."
                    } else if res == -13 {
                        detail = "XISO validation failed after conversion (code -13)."
                    } else {
                        detail = "Error converting GOD to XISO for \(suggestedTitle) (code \(res))."
                    }
                    self.errorMessage = detail
                }
            }
        }
    }

    // Create a new XISO from the current USB/local folder: auto-detects GOD (SVOD) packages inside .data/, 00007000/, or TitleID/ before falling back to loose folder (-c)
    func createXISOFromCurrentUSBFolder(
        savedLabel: String,
        cancelledLabel: String = "Conversion cancelled.",
        validBadge: String = "Valid XISO"
    ) {
        guard !isUSBTaskBusy, !currentUSBPath.isEmpty else { return }

        // 1. User is directly inside a .data folder containing Data0000..DataXXXX
        if currentUSBFolderHasData0000 {
            let folderName = URL(fileURLWithPath: currentUSBPath).deletingPathExtension().lastPathComponent
            let chunks = UInt32(usbItems.filter { !$0.isDirectory && $0.name.lowercased().hasPrefix("data") }.count)
            convertGodDirToXISO(
                dataDirPath: currentUSBPath,
                suggestedTitle: folderName,
                chunkCount: max(1, chunks),
                savedLabel: savedLabel,
                cancelledLabel: cancelledLabel,
                validBadge: validBadge
            )
            return
        }

        // 2. Current folder directly contains a GOD package (e.g. user is inside 00007000/)
        if let godItem = usbItems.first(where: { $0.canConvertToXISO && !$0.displayTitle.isEmpty }) ??
            usbItems.first(where: { $0.canConvertToXISO }) {
            let title = godItem.displayTitle.isEmpty ? URL(fileURLWithPath: godItem.godDataPath).deletingPathExtension().lastPathComponent : godItem.displayTitle
            convertGodDirToXISO(
                dataDirPath: godItem.godDataPath,
                suggestedTitle: title,
                chunkCount: max(1, godItem.godChunkCount),
                savedLabel: savedLabel,
                cancelledLabel: cancelledLabel,
                validBadge: validBadge
            )
            return
        }

        // 3. Nested GOD package under current folder (e.g. user is inside <TitleID>/ which contains 00007000/<hash>.data)
        var scannedGames = [xiso_god_entry_t](repeating: xiso_god_entry_t(), count: 16)
        var scannedCount: UInt32 = 0
        let scanRc = xiso_scan_usb_god_games(currentUSBPath, &scannedGames, 16, &scannedCount)
        if scanRc == 0 && scannedCount > 0 {
            let g = scannedGames[0]
            let dataPath: String = withUnsafePointer(to: g.data_dir_path) { ptr in
                ptr.withMemoryRebound(to: CChar.self, capacity: 1024) { String(cString: $0) }
            }
            let titleStr: String = withUnsafePointer(to: g.title_name) { ptr in
                ptr.withMemoryRebound(to: CChar.self, capacity: 128) { String(cString: $0) }
            }
            if !dataPath.isEmpty {
                let fallbackTitle = URL(fileURLWithPath: dataPath).deletingPathExtension().lastPathComponent
                convertGodDirToXISO(
                    dataDirPath: dataPath,
                    suggestedTitle: titleStr.isEmpty ? fallbackTitle : titleStr,
                    chunkCount: max(1, g.chunk_count),
                    savedLabel: savedLabel,
                    cancelledLabel: cancelledLabel,
                    validBadge: validBadge
                )
                return
            }
        }

        // 4. Genuine loose extracted Xbox game folder (-c mode)
        isUSBTaskBusy = true
        usbTaskIsCancellable = false
        errorMessage = ""
        usbStatusMessage = ""
        lastUSBSavedURL = nil
        lastGodValidationSummary = ""
        lastConvertedGodSourceDir = nil
        lastConvertedGodHeaderPath = nil
        usbTaskLabel = "..."
        usbTaskProcessed = 0
        usbTaskTotal = UInt32(max(1, usbItems.count))
        usbBytesProcessed = 0
        usbTotalBytes = 0

        let folderName = Self.sanitizeFilename(URL(fileURLWithPath: currentUSBPath).lastPathComponent)
        let fileName = "\(folderName).xiso.iso"
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destURL = docsDir.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: destURL)
        let srcPath = currentUSBPath
        let patch = patchXbe

        activeProgressBridge = { [weak self] fname, proc, tot in
            self?.usbTaskLabel = fname
            self?.usbTaskProcessed = proc
            self?.usbTaskTotal = tot
        }

        DispatchQueue.global(qos: .userInitiated).async {
            XISOLogger.shared.logSync("USB_FOLDER_TO_XISO start src=\(srcPath) dst=\(destURL.path) patch=\(patch)")
            let res = xiso_create_from_folder(srcPath, destURL.path, patch, cProgressCallback, nil)
            XISOLogger.shared.logSync("USB_FOLDER_TO_XISO done rc=\(res)")
            DispatchQueue.main.async {
                activeProgressBridge = nil
                self.isUSBTaskBusy = false
                if res == 0 {
                    self.lastUSBSavedURL = destURL
                    self.lastUSBSavedIsISO = true
                    self.exportURL = destURL
                    self.usbStatusMessage = "\(savedLabel): Extract-XISO/\(fileName)"
                    self.refreshLocalDocumentsFolders()
                } else {
                    self.errorMessage = "Error creating XISO from folder (code \(res))."
                }
            }
        }
    }

    // Direct Download of ANY file or folder (DLC, Title Update, XBLA, Save, etc.) from USB to iPhone!
    func downloadUSBItemToiPhone(srcPath: String, displayName: String, savedLabel: String) {
        guard !isUSBTaskBusy else { return }
        isUSBTaskBusy = true
        usbTaskIsCancellable = false
        errorMessage = ""
        usbStatusMessage = ""
        lastUSBSavedURL = nil
        lastGodValidationSummary = ""
        lastConvertedGodSourceDir = nil
        lastConvertedGodHeaderPath = nil
        usbTaskLabel = displayName
        usbTaskProcessed = 0
        usbTaskTotal = 1
        usbBytesProcessed = 0
        usbTotalBytes = 0

        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let downloadsDir = docsDir.appendingPathComponent("USB_Downloads")
        try? FileManager.default.createDirectory(at: downloadsDir, withIntermediateDirectories: true)

        let rawBase = URL(fileURLWithPath: srcPath).lastPathComponent
        let destName = rawBase.isEmpty ? Self.sanitizeFilename(displayName) : rawBase
        let destURL = downloadsDir.appendingPathComponent(destName)
        try? FileManager.default.removeItem(at: destURL)

        activeProgressBridge = { [weak self] fname, proc, tot in
            self?.usbTaskLabel = fname
            self?.usbTaskProcessed = proc
            self?.usbTaskTotal = tot
        }

        DispatchQueue.global(qos: .userInitiated).async {
            XISOLogger.shared.log("USB_DOWNLOAD start src=\(srcPath) dst=\(destURL.path)")
            let res = xiso_copy_usb_item_to_local(srcPath, destURL.path, cProgressCallback, nil)
            XISOLogger.shared.log("USB_DOWNLOAD done rc=\(res)")
            DispatchQueue.main.async {
                activeProgressBridge = nil
                self.isUSBTaskBusy = false
                if res == 0 {
                    self.lastUSBSavedURL = destURL
                    self.lastUSBSavedIsISO = false
                    self.exportURL = destURL
                    self.usbStatusMessage = "\(savedLabel): Extract-XISO/USB_Downloads/\(destName)"
                    NativeFilesPresenter.shared.presentExport(url: destURL)
                } else {
                    self.errorMessage = "Error downloading \(displayName) (code \(res))."
                }
            }
        }
    }

    // MARK: - Local Documents Folder Browser & Streaming .ZIP Import (Zero Picker Dependency!)

    struct LocalDocumentsFolder: Identifiable {
        let id: String
        let name: String
        let url: URL
        let subtitle: String
        let isZipImport: Bool
    }

    func refreshLocalDocumentsFolders() {
        DispatchQueue.global(qos: .userInitiated).async {
            let fm = FileManager.default
            guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
            var found: [LocalDocumentsFolder] = []

            let skipNames: Set<String> = ["Imports", "USB_Downloads", "USB_XISO", "USB_Imports", "__MACOSX"]
            if let topItems = try? fm.contentsOfDirectory(
                at: docs,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: []
            ) {
                for item in topItems {
                    let name = item.lastPathComponent
                    if name.hasPrefix(".") || skipNames.contains(name) { continue }
                    let isDir = (try? item.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                    if !isDir { continue }
                    let childCount = (try? fm.contentsOfDirectory(atPath: item.path).filter { !$0.hasPrefix(".") }.count) ?? 0
                    found.append(
                        LocalDocumentsFolder(
                            id: item.path,
                            name: name,
                            url: item,
                            subtitle: "Extract-XISO/\(name) · \(childCount) items",
                            isZipImport: false
                        )
                    )
                }
            }

            let zipImportsDir = docs.appendingPathComponent("USB_Imports", isDirectory: true)
            if let zipItems = try? fm.contentsOfDirectory(
                at: zipImportsDir,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: []
            ) {
                for item in zipItems {
                    let name = item.lastPathComponent
                    if name.hasPrefix(".") || name == "__MACOSX" { continue }
                    let isDir = (try? item.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                    if !isDir { continue }
                    let childCount = (try? fm.contentsOfDirectory(atPath: item.path).filter { !$0.hasPrefix(".") }.count) ?? 0
                    found.append(
                        LocalDocumentsFolder(
                            id: item.path,
                            name: name,
                            url: item,
                            subtitle: "ZIP Import · \(childCount) items",
                            isZipImport: true
                        )
                    )
                }
            }

            found.sort { a, b in
                let aIsContent = a.name.caseInsensitiveCompare("Content") == .orderedSame
                let bIsContent = b.name.caseInsensitiveCompare("Content") == .orderedSame
                if aIsContent != bIsContent { return aIsContent }
                return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
            }

            DispatchQueue.main.async {
                self.localDocumentsFolders = found
            }
        }
    }

    func deleteLocalFolder(_ folder: LocalDocumentsFolder) {
        DispatchQueue.global(qos: .userInitiated).async {
            try? FileManager.default.removeItem(at: folder.url)
            XISOLogger.shared.log("LOCAL_FOLDER deleted path=\(folder.url.path)")
            self.refreshLocalDocumentsFolders()
        }
    }

    func closeXboxUSBExplorer() {
        releaseUSBSecurityScope()
        usbRootPath = nil
        currentUSBPath = ""
        usbItems = []
        usbDriveLabel = ""
        usbStatusMessage = ""
        errorMessage = ""
        refreshLocalDocumentsFolders()
    }

    func importZipFolder(from zipURL: URL, extractingLabel: String) {
        guard !isUSBTaskBusy else { return }
        isUSBTaskBusy = true
        usbTaskIsCancellable = false
        errorMessage = ""
        usbStatusMessage = extractingLabel
        lastGodValidationSummary = ""
        lastConvertedGodSourceDir = nil
        lastConvertedGodHeaderPath = nil
        usbTaskLabel = zipURL.lastPathComponent
        usbTaskProcessed = 0
        usbTaskTotal = 1
        usbBytesProcessed = 0
        usbTotalBytes = 0

        let fm = FileManager.default
        let docsDir = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        let importsRoot = docsDir.appendingPathComponent("USB_Imports", isDirectory: true)
        try? fm.createDirectory(at: importsRoot, withIntermediateDirectories: true)

        let rawStem = zipURL.deletingPathExtension().lastPathComponent
        let cleanStem = Self.sanitizeFilename(rawStem)
        let destURL = importsRoot.appendingPathComponent(cleanStem, isDirectory: true)
        try? fm.removeItem(at: destURL)

        activeProgressBridge = { [weak self] fname, proc, tot in
            self?.usbTaskLabel = fname
            self?.usbTaskProcessed = proc
            self?.usbTaskTotal = tot
        }

        DispatchQueue.global(qos: .userInitiated).async {
            XISOLogger.shared.log("ZIP_EXTRACT start src=\(zipURL.path) dst=\(destURL.path)")
            let rc = xiso_extract_zip(zipURL.path, destURL.path, cProgressCallback, nil)
            XISOLogger.shared.log("ZIP_EXTRACT done rc=\(rc)")

            // Clean up staged temp zip to save iPhone storage
            if zipURL.path.contains("/ZipImport/") || zipURL.path.contains("/tmp/") {
                try? fm.removeItem(at: zipURL)
            }

            // Smart unwrap: if ZIP extracted a single top-level directory (e.g. Content/), open it directly
            var targetToOpen = destURL
            if rc == 0,
               let children = try? fm.contentsOfDirectory(
                   at: destURL,
                   includingPropertiesForKeys: [.isDirectoryKey],
                   options: [.skipsHiddenFiles]
               ) {
                let realChildren = children.filter { $0.lastPathComponent != "__MACOSX" }
                if realChildren.count == 1,
                   let only = realChildren.first,
                   ((try? only.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false) {
                    targetToOpen = only
                }
            }

            DispatchQueue.main.async {
                activeProgressBridge = nil
                self.isUSBTaskBusy = false
                self.refreshLocalDocumentsFolders()
                if rc == 0 {
                    self.openXboxUSBRoot(at: targetToOpen)
                } else {
                    self.usbStatusMessage = ""
                    self.errorMessage = "ZIP extraction failed (code \(rc)). Make sure the selected file is a valid .zip archive."
                }
            }
        }
    }

    private static func sanitizeFilename(_ input: String) -> String {
        let invalid = CharacterSet(charactersIn: "/:\\?%*|\"<>")
        let cleaned = input.components(separatedBy: invalid).joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "xbox360_game" : cleaned
    }
}

// MARK: - Credits & Settings Views

struct CreditsView: View {
    var body: some View {
        List {
            Section(header: Text("Open Source & Upstream Project")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Extract-XISO for iOS")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("This application is Open Source software released under the BSD 4-Clause License. It is the native iOS port of the official extract-xiso command-line utility.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    if let url = URL(string: "https://github.com/xboxdev/extract-xiso") {
                        Link("https://github.com/xboxdev/extract-xiso", destination: url)
                            .font(.caption.monospaced())
                            .foregroundColor(.green)
                    }
                    Text("Originally created by in <in@fishtank.com> and maintained by the XboxDev open-source community.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section(header: Text("Software & Technologies Used")) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("• Google AI Studio — Engineered and developed with Google AI Studio")
                    Text("• Swift 5 & SwiftUI — Native iOS interface & multi-language localization")
                    Text("• UIKit DocumentPicker — Zero-copy USB/Files access & LiveContainer compatibility")
                    Text("• C11 & POSIX File I/O (XISOBridge) — 64-bit binary XDVDFS parser, AVL folder-to-XISO (-c) builder, Xbox 360 hidden FAT32 USB explorer, SVOD/GOD-to-XISO streaming converter, DLC/STFS downloader, Redump XGD1/XGD2/XGD3 partition detector, and .xbe media flag patcher")
                    Text("• XcodeGen & GitHub Actions — Automated macOS cloud build pipeline for unsigned .ipa generation")
                    Text("• React, TypeScript, Vite & Tailwind CSS — Companion web application & streaming ZIP64 archive engine")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.vertical, 4)
            }

            Section {
                HStack {
                    Spacer()
                    Text("Created with ❤️ by hiperema")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Credits")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }
}

struct SettingsLanguageSheet: View {
    @Binding var selectedLanguage: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""

    private var l10n: L10nStrings {
        getLocalizedStrings(for: selectedLanguage)
    }

    private var filteredLanguages: [AppLanguageOption] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return SUPPORTED_IOS_LANGUAGES }
        return SUPPORTED_IOS_LANGUAGES.filter {
            $0.nativeName.localizedCaseInsensitiveContains(q) ||
            $0.englishName.localizedCaseInsensitiveContains(q) ||
            $0.code.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        NavigationView {
            List {
                Section(header: Text(l10n.languageSectionTitle)) {
                    ForEach(filteredLanguages) { lang in
                        Button {
                            selectedLanguage = lang.code
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lang.nativeName)
                                        .font(.body.weight(.semibold))
                                        .foregroundColor(.primary)
                                    Text(lang.englishName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                if selectedLanguage == lang.code {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                }

                Section(header: Text("About")) {
                    NavigationLink(destination: CreditsView()) {
                        HStack(spacing: 12) {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Credits")
                                    .font(.body.weight(.semibold))
                                    .foregroundColor(.primary)
                                Text("Open Source, XboxDev & Software Stack")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }

                    NavigationLink(destination: DiagnosticLogView()) {
                        HStack(spacing: 12) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .foregroundColor(.cyan)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Diagnostic Log")
                                    .font(.body.weight(.semibold))
                                    .foregroundColor(.primary)
                                Text("Extract-XISO/ExtractXISO_log.txt")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: l10n.searchLanguagePlaceholder)
            .navigationTitle(l10n.settingsTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(l10n.doneButton) {
                        dismiss()
                    }
                    .foregroundColor(.green)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct DiagnosticLogView: View {
    @State private var logText: String = XISOLogger.shared.readAll()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                Text(logText)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .textSelection(.enabled)
            }
            .background(Color.black)

            HStack(spacing: 10) {
                Button {
                    logText = XISOLogger.shared.readAll()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.12))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Button {
                    NativeFilesPresenter.shared.presentShare(url: XISOLogger.shared.logFileURL)
                } label: {
                    Label("Share Log", systemImage: "square.and.arrow.up")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color(red: 0.063, green: 0.486, blue: 0.063))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Button {
                    XISOLogger.shared.clear()
                    logText = XISOLogger.shared.readAll()
                } label: {
                    Label("Clear", systemImage: "trash")
                        .font(.caption.bold())
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(Color.red.opacity(0.25))
                        .foregroundColor(.red)
                        .cornerRadius(10)
                }
            }
            .padding(12)
            .background(Color(red: 0.067, green: 0.094, blue: 0.153))
        }
        .navigationTitle("ExtractXISO_log.txt")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            logText = XISOLogger.shared.readAll()
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Interactive 4-Step Xbox 360 USB Setup Guide (No PC Needed, Localized in 25 Languages)

struct XboxUSBSetupGuideSheet: View {
    let selectedLanguage: String
    let onFinishAndImportZip: () -> Void
    let onFinishAndPickFolder: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var currentStep: Int = 1
    @State private var createdContentSuccessfully: Bool = false

    private let xboxGreen = Color(red: 0.063, green: 0.486, blue: 0.063)
    private let darkBg = Color(red: 0.035, green: 0.051, blue: 0.086)
    private let cardBg = Color(red: 0.067, green: 0.094, blue: 0.153)

    private var guide: USBGuideL10n {
        getUSBGuideStrings(for: selectedLanguage)
    }

    private var importL10n: USBImportL10n {
        getUSBImportStrings(for: selectedLanguage)
    }

    var body: some View {
        NavigationView {
            ZStack {
                darkBg.ignoresSafeArea()

                VStack(spacing: 18) {
                    // Step Progress Indicator (1..4)
                    HStack(spacing: 8) {
                        ForEach(1...4, id: \.self) { step in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    currentStep = step
                                }
                            } label: {
                                VStack(spacing: 4) {
                                    ZStack {
                                        Circle()
                                            .fill(step == currentStep ? xboxGreen : (step < currentStep ? Color.green.opacity(0.35) : Color.white.opacity(0.1)))
                                            .frame(width: 30, height: 30)
                                        if step < currentStep || (step == 2 && createdContentSuccessfully) {
                                            Image(systemName: "checkmark")
                                                .font(.caption.bold())
                                                .foregroundColor(.white)
                                        } else {
                                            Text("\(step)")
                                                .font(.caption.bold())
                                                .foregroundColor(.white)
                                        }
                                    }
                                    Rectangle()
                                        .fill(step <= currentStep ? xboxGreen : Color.white.opacity(0.12))
                                        .frame(height: 3)
                                        .cornerRadius(2)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                    Text("\(guide.stepCounterPrefix) \(currentStep) / 4")
                        .font(.caption.bold().monospaced())
                        .foregroundColor(.green)

                    ScrollView {
                        VStack(spacing: 18) {
                            stepContentCard
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                    }

                    // Bottom Step Navigation Bar
                    HStack(spacing: 12) {
                        if currentStep > 1 {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    currentStep -= 1
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "chevron.left")
                                    Text(guide.prevButton)
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Color.white.opacity(0.12))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }

                        if currentStep < 4 {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    currentStep += 1
                                }
                            } label: {
                                HStack {
                                    Text(guide.nextButton)
                                        .fontWeight(.semibold)
                                    Image(systemName: "chevron.right")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(xboxGreen)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle(guide.guideNavTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(guide.closeButton) {
                        dismiss()
                    }
                    .foregroundColor(.green)
                }
            }
        }
        .navigationViewStyle(.stack)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var stepContentCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch currentStep {
            case 1:
                HStack(spacing: 12) {
                    Image(systemName: "externaldrive.fill.badge.minus")
                        .font(.system(size: 34))
                        .foregroundColor(.green)
                    Text(guide.step1Title)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }

                Text(guide.step1Body)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.cyan)
                    Text(guide.step1Tip)
                        .font(.caption)
                        .foregroundColor(.cyan)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .background(Color.cyan.opacity(0.12))
                .cornerRadius(10)

            case 2:
                HStack(spacing: 12) {
                    Image(systemName: "folder.fill.badge.plus")
                        .font(.system(size: 34))
                        .foregroundColor(.green)
                    Text(guide.step2Title)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }

                Text(guide.step2Body)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 4) {
                    Text("NO NAME/")
                        .font(.caption.monospaced().bold())
                        .foregroundColor(.gray)
                    Text(" └── Content/")
                        .font(.caption.monospaced().bold())
                        .foregroundColor(.green)
                    Text("      └── 0000000000000000/")
                        .font(.caption.monospaced().bold())
                        .foregroundColor(.green)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.black.opacity(0.35))
                .cornerRadius(8)

                Button {
                    NativeFilesPresenter.shared.presentCreateXboxContentFolder { success in
                        if success {
                            createdContentSuccessfully = true
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "folder.badge.plus")
                        Text(guide.step2CreateButton)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(xboxGreen)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }

                if createdContentSuccessfully {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(guide.step2CreatedSuccess)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.green)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.green.opacity(0.14))
                    .cornerRadius(10)
                }

            case 3:
                HStack(spacing: 12) {
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 34))
                        .foregroundColor(.green)
                    Text(guide.step3Title)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }

                Text(guide.step3Body)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(guide.step3Warning)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .background(Color.orange.opacity(0.14))
                .cornerRadius(10)

            default:
                HStack(spacing: 12) {
                    Image(systemName: "opticaldisc.fill")
                        .font(.system(size: 34))
                        .foregroundColor(.green)
                    Text(guide.step4Title)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }

                Text(guide.step4Body)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundColor(.cyan)
                    Text(importL10n.step4AltHint)
                        .font(.caption)
                        .foregroundColor(.cyan)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .background(Color.cyan.opacity(0.12))
                .cornerRadius(10)

                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                        onFinishAndImportZip()
                    }
                } label: {
                    HStack {
                        Image(systemName: "doc.zipper")
                        Text(importL10n.importZipButton)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(xboxGreen)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }

                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                        onFinishAndPickFolder()
                    }
                } label: {
                    HStack {
                        Image(systemName: "folder.fill")
                        Text(guide.step4SelectButton)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.1))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBg)
        .cornerRadius(16)
    }
}

// MARK: - Main ContentView (Direct Native UIKit Pickers + Full-Screen NavigationStack for Feather & LiveContainer)

private enum ActiveModalSheet: String, Identifiable {
    case settings
    case usbGuide
    var id: String { rawValue }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var vm = XISOViewModel()
    @AppStorage("extract_xiso_language") private var selectedLanguage: String = "system"
    @State private var activeTab: MainAppTab = .extract
    @State private var activeModalSheet: ActiveModalSheet?
    @State private var showDeleteSourceAlert: Bool = false

    private let xboxGreen = Color(red: 0.063, green: 0.486, blue: 0.063)
    private let darkBg = Color(red: 0.035, green: 0.051, blue: 0.086)
    private let cardBg = Color(red: 0.067, green: 0.094, blue: 0.153)

    private var l10n: L10nStrings {
        getLocalizedStrings(for: selectedLanguage)
    }

    private var usbGuideL10n: USBGuideL10n {
        getUSBGuideStrings(for: selectedLanguage)
    }

    private var usbImportL10n: USBImportL10n {
        getUSBImportStrings(for: selectedLanguage)
    }

    private var godL10n: GodConvertL10n {
        getGodConvertStrings(for: selectedLanguage)
    }

    var body: some View {
        Group {
            if #available(iOS 16.0, *) {
                NavigationStack {
                    mainScaffold
                }
            } else {
                NavigationView {
                    mainScaffold
                }
                .navigationViewStyle(.stack)
            }
        }
        .sheet(item: $activeModalSheet) { sheet in
            switch sheet {
            case .settings:
                SettingsLanguageSheet(selectedLanguage: $selectedLanguage)
            case .usbGuide:
                XboxUSBSetupGuideSheet(
                    selectedLanguage: selectedLanguage,
                    onFinishAndImportZip: {
                        triggerZipPicker()
                    },
                    onFinishAndPickFolder: {
                        triggerFolderPicker()
                    }
                )
            }
        }
        .alert(godL10n.deleteSourceAlertTitle, isPresented: $showDeleteSourceAlert) {
            Button(godL10n.deleteConfirmButton, role: .destructive) {
                vm.deleteLastConvertedGodSource(deletedStatus: godL10n.deletedSourceStatus)
            }
            Button(godL10n.cancelButton, role: .cancel) {}
        } message: {
            Text(godL10n.deleteSourceAlertMessage)
        }
        .onAppear {
            vm.refreshLocalDocumentsFolders()
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                vm.refreshLocalDocumentsFolders()
            }
        }
        .onOpenURL { incomingURL in
            XISOLogger.shared.logSync("ON_OPEN_URL url=\(incomingURL.absoluteString)")
            if incomingURL.pathExtension.lowercased() == "zip" {
                activeTab = .usbCreate
                vm.importZipFolder(from: incomingURL, extractingLabel: usbImportL10n.extractingZipTitle)
            } else {
                activeTab = .extract
                vm.loadISO(from: incomingURL, readingLabel: l10n.readingStatus)
            }
        }
    }

    private func triggerIsoPicker() {
        XISOLogger.shared.logSync("UI_ACTION tap Open XISO (direct UIKit UIDocumentPickerViewController)")
        let reading = l10n.readingStatus
        NativeFilesPresenter.shared.presentOpenIsoPicker(
            onPick: { pickedURL in
                activeTab = .extract
                vm.loadISO(from: pickedURL, readingLabel: reading)
            },
            onError: { msg in
                vm.errorMessage = msg
            }
        )
    }

    private func triggerZipPicker() {
        XISOLogger.shared.logSync("UI_ACTION tap Import .ZIP Folder (direct UIKit asCopy=true)")
        let extracting = usbImportL10n.extractingZipTitle
        NativeFilesPresenter.shared.presentOpenZipPicker(
            onPick: { pickedURL in
                activeTab = .usbCreate
                vm.importZipFolder(from: pickedURL, extractingLabel: extracting)
            },
            onError: { msg in
                vm.errorMessage = msg
            }
        )
    }

    private func triggerFolderPicker() {
        XISOLogger.shared.logSync("UI_ACTION tap Select Xbox USB / Folder (direct UIKit [public.folder])")
        NativeFilesPresenter.shared.presentOpenFolderPicker(
            onPick: { pickedURL in
                activeTab = .usbCreate
                vm.openXboxUSBRoot(at: pickedURL)
            },
            onError: { msg in
                vm.errorMessage = msg
            }
        )
    }

    private var mainScaffold: some View {
        ZStack {
            darkBg.ignoresSafeArea()

            VStack(spacing: 0) {
                Picker("", selection: $activeTab) {
                    Text(l10n.tabExtract).tag(MainAppTab.extract)
                    Text(l10n.tabUsbCreate).tag(MainAppTab.usbCreate)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(cardBg)

                if !vm.errorMessage.isEmpty {
                    HStack {
                        Text(vm.errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                        Spacer()
                        Button {
                            vm.errorMessage = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                        }
                    }
                    .padding(12)
                    .background(Color.red.opacity(0.15))
                }

                if activeTab == .extract {
                    extractTabContent
                } else {
                    usbExplorerTabContent
                }
            }
        }
        .navigationTitle("Extract-XISO")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    activeModalSheet = .settings
                } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundColor(.green)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    if activeTab == .extract {
                        triggerIsoPicker()
                    } else {
                        triggerZipPicker()
                    }
                } label: {
                    Image(systemName: activeTab == .extract ? "opticaldisc" : "doc.zipper")
                        .foregroundColor(.green)
                }
            }
        }
    }

    // MARK: - Tab 1: Extract / Browse XISO

    @ViewBuilder
    private var extractTabContent: some View {
        if vm.isLoadingISO {
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.4)
                    .tint(.green)
                Text(vm.statusMessage)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if vm.isoURL == nil {
            emptyStateView
        } else {
            volumeHeaderBar
            if vm.isExtracting {
                extractionProgressView
            }
            breadcrumbBar
            fileListView
            bottomToolbar
        }
    }

    // MARK: - Tab 2: Full Xbox 360 USB Directory Explorer (Hidden Content + Selective XISO + DLC Download)

    @ViewBuilder
    private var usbExplorerTabContent: some View {
        if vm.usbRootPath == nil {
            ScrollView {
                VStack(spacing: 16) {
                    if vm.isUSBTaskBusy {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                ProgressView()
                                    .tint(.green)
                                Text(vm.usbStatusMessage.isEmpty ? usbImportL10n.extractingZipTitle : vm.usbStatusMessage)
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(vm.usbTaskProcessed)/\(max(1, vm.usbTaskTotal))")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.green)
                            }
                            Text(vm.usbTaskLabel)
                                .font(.caption.monospaced())
                                .foregroundColor(.gray)
                                .lineLimit(1)
                            ProgressView(value: Double(vm.usbTaskProcessed), total: Double(max(1, vm.usbTaskTotal)))
                                .tint(.green)
                        }
                        .padding(14)
                        .background(cardBg)
                        .cornerRadius(14)
                    }

                    VStack(spacing: 10) {
                        Image(systemName: "externaldrive.fill.badge.plus")
                            .font(.system(size: 48))
                            .foregroundColor(.green)

                        Text(l10n.usbEmptyTitle)
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)

                        Text(l10n.usbEmptySubtitle)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    // Primary 100%-reliable Action: Import .ZIP Folder (single-file asCopy: true)
                    Button {
                        triggerZipPicker()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "doc.zipper")
                            Text(usbImportL10n.importZipButton)
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.white)
                        .padding(.vertical, 14)
                        .background(xboxGreen)
                        .cornerRadius(12)
                    }
                    .disabled(vm.isUSBTaskBusy)

                    // Secondary Actions Row: Direct USB Folder Picker + 4-Step USB Setup Guide
                    HStack(spacing: 10) {
                        Button {
                            triggerFolderPicker()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "folder.fill")
                                Text(usbImportL10n.directFolderButton)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 10)
                            .background(cardBg)
                            .cornerRadius(10)
                        }
                        .disabled(vm.isUSBTaskBusy)

                        Button {
                            activeModalSheet = .usbGuide
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "book.fill")
                                Text(usbGuideL10n.guideButtonTitle)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.green)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 10)
                            .background(Color.green.opacity(0.14))
                            .cornerRadius(10)
                        }
                    }

                    // Always-Visible Direct Local Folders Card ("On My iPhone -> Extract-XISO") — ZERO Picker Needed!
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "iphone")
                                .foregroundColor(.green)
                            Text(usbImportL10n.localFoldersTitle)
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                                .lineLimit(2)
                            Spacer()
                            Button {
                                vm.refreshLocalDocumentsFolders()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.green)
                                    .padding(6)
                                    .background(Color.green.opacity(0.14))
                                    .cornerRadius(8)
                            }
                        }

                        if vm.localDocumentsFolders.isEmpty {
                            Text(usbImportL10n.localFoldersEmptyHint)
                                .font(.caption)
                                .foregroundColor(.gray)
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            VStack(spacing: 8) {
                                ForEach(vm.localDocumentsFolders) { folder in
                                    HStack(spacing: 10) {
                                        Button {
                                            vm.openXboxUSBRoot(at: folder.url)
                                        } label: {
                                            HStack(spacing: 10) {
                                                Image(systemName: folder.isZipImport ? "archivebox.fill" : "folder.fill")
                                                    .font(.title3)
                                                    .foregroundColor(.green)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(folder.name)
                                                        .font(.subheadline.bold())
                                                        .foregroundColor(.white)
                                                        .lineLimit(1)
                                                    Text(folder.subtitle)
                                                        .font(.caption2.monospaced())
                                                        .foregroundColor(.gray)
                                                        .lineLimit(1)
                                                }
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.caption.bold())
                                                    .foregroundColor(.green)
                                            }
                                            .padding(.vertical, 10)
                                            .padding(.horizontal, 12)
                                            .background(Color.white.opacity(0.06))
                                            .cornerRadius(10)
                                        }
                                        .buttonStyle(.plain)

                                        Button {
                                            vm.deleteLocalFolder(folder)
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.caption)
                                                .foregroundColor(.red.opacity(0.85))
                                                .padding(10)
                                                .background(Color.red.opacity(0.12))
                                                .cornerRadius(8)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        Button {
                            NativeFilesPresenter.shared.openAppDocumentsInFilesApp()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "folder.fill")
                                Text(usbImportL10n.openInFilesButton)
                                    .font(.caption.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.cyan)
                            .padding(.vertical, 10)
                            .background(Color.cyan.opacity(0.12))
                            .cornerRadius(10)
                        }
                    }
                    .padding(14)
                    .background(cardBg)
                    .cornerRadius(14)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
        } else {
            VStack(spacing: 0) {
                // Connected Xbox USB Header
                HStack(spacing: 10) {
                    Button {
                        vm.closeXboxUSBExplorer()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.gray)
                    }
                    .disabled(vm.isUSBTaskBusy)

                    Image(systemName: "externaldrive.fill")
                        .foregroundColor(.green)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(vm.usbDriveLabel)
                            .font(.headline)
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(vm.usbRelativePathDisplay)
                            .font(.caption.monospaced())
                            .foregroundColor(.green)
                            .lineLimit(1)
                    }
                    Spacer()
                    Button {
                        activeModalSheet = .usbGuide
                    } label: {
                        Image(systemName: "questionmark.circle.fill")
                            .foregroundColor(.green)
                    }
                    Button(l10n.changeFolderButton) {
                        vm.closeXboxUSBExplorer()
                    }
                    .font(.caption.bold())
                    .foregroundColor(.green)
                    .disabled(vm.isUSBTaskBusy)
                }
                .padding(12)
                .background(cardBg)

                // Back Navigation Bar
                if vm.canGoUpInUSB {
                    HStack {
                        Button {
                            vm.navigateUSBUp()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text(l10n.backButton)
                            }
                            .font(.caption.bold())
                            .foregroundColor(.green)
                        }
                        Spacer()
                        Text("\(vm.usbItems.count) items")
                            .font(.caption2.monospaced())
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.25))
                }

                // Active USB Task Progress Bar (GOD->XISO streaming conversion or DLC/File download)
                if vm.isUSBTaskBusy {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text(
                                vm.usbTotalBytes > 0
                                    ? "\(godL10n.convertingPrefix) \(vm.usbTaskLabel) (\(vm.usbTaskProcessed)/\(max(1, vm.usbTaskTotal)))"
                                    : vm.usbTaskLabel
                            )
                            .font(.caption.monospaced().weight(.semibold))
                            .foregroundColor(.green)
                            .lineLimit(1)
                            Spacer()
                            if vm.usbTotalBytes > 0 {
                                let pct = min(100, Int((Double(vm.usbBytesProcessed) / Double(max(1, vm.usbTotalBytes))) * 100.0))
                                Text("\(pct)%")
                                    .font(.caption.monospaced().bold())
                                    .foregroundColor(.white)
                            } else {
                                Text("\(vm.usbTaskProcessed) / \(max(1, vm.usbTaskTotal))")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.white)
                            }
                        }

                        if vm.usbTotalBytes > 0 {
                            ProgressView(
                                value: Double(min(vm.usbBytesProcessed, vm.usbTotalBytes)),
                                total: Double(max(1, vm.usbTotalBytes))
                            )
                            .tint(.green)
                        } else {
                            ProgressView(
                                value: Double(vm.usbTaskProcessed),
                                total: Double(max(1, vm.usbTaskTotal))
                            )
                            .tint(.green)
                        }

                        HStack {
                            if vm.usbTotalBytes > 0 {
                                let doneStr = ByteCountFormatter.string(fromByteCount: Int64(vm.usbBytesProcessed), countStyle: .file)
                                let totStr = ByteCountFormatter.string(fromByteCount: Int64(vm.usbTotalBytes), countStyle: .file)
                                Text("\(doneStr) / \(totStr)")
                                    .font(.caption2.monospaced())
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            if vm.usbTaskIsCancellable {
                                Button {
                                    vm.cancelActiveUSBTask()
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "xmark.circle.fill")
                                        Text(godL10n.cancelButton)
                                            .fontWeight(.semibold)
                                    }
                                    .font(.caption2)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.red.opacity(0.25))
                                    .foregroundColor(.red)
                                    .cornerRadius(7)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.black.opacity(0.45))
                }

                // Saved File / Validated XISO Banner
                if let savedURL = vm.lastUSBSavedURL, !vm.isUSBTaskBusy {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(vm.usbStatusMessage)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                if !vm.lastGodValidationSummary.isEmpty {
                                    Text(vm.lastGodValidationSummary)
                                        .font(.caption2.monospaced())
                                        .foregroundColor(.green)
                                        .lineLimit(1)
                                }
                            }
                        }

                        if vm.lastUSBSavedIsISO {
                            Button {
                                activeTab = .extract
                                vm.loadISO(from: savedURL, readingLabel: l10n.readingStatus)
                            } label: {
                                HStack {
                                    Image(systemName: "opticaldisc.fill")
                                    Text(godL10n.openInExtractButton)
                                        .fontWeight(.bold)
                                }
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(xboxGreen)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                        }

                        HStack(spacing: 10) {
                            Button {
                                vm.exportURL = savedURL
                                vm.exportCurrentFileToFiles()
                            } label: {
                                HStack {
                                    Image(systemName: "folder.fill")
                                    Text(l10n.saveToFilesButton)
                                        .fontWeight(.semibold)
                                }
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(vm.lastUSBSavedIsISO ? Color.white.opacity(0.12) : xboxGreen)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }

                            if vm.lastConvertedGodSourceDir != nil {
                                Button {
                                    showDeleteSourceAlert = true
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: "trash.fill")
                                        Text(godL10n.deleteSourceButton)
                                            .fontWeight(.semibold)
                                            .lineLimit(1)
                                    }
                                    .font(.caption)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(Color.red.opacity(0.22))
                                    .foregroundColor(.red)
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.green.opacity(0.15))
                }

                // Directory Listing
                if vm.isListingUSB {
                    VStack(spacing: 12) {
                        ProgressView().tint(.green)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if vm.usbItems.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "folder")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        Text(l10n.emptyFolderLabel)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(vm.usbItems) { item in
                        usbDirectoryRow(item)
                            .listRowBackground(cardBg)
                    }
                    .listStyle(.plain)
                }

                // Contextual Bottom Action Bar for Current Directory
                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        // Always allow downloading the current folder (e.g. a whole DLC folder 00000002 or TitleID)
                        if vm.canGoUpInUSB {
                            Button {
                                let name = URL(fileURLWithPath: vm.currentUSBPath).lastPathComponent
                                vm.downloadUSBItemToiPhone(
                                    srcPath: vm.currentUSBPath,
                                    displayName: name,
                                    savedLabel: l10n.savedOnIphoneLabel
                                )
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.down.circle.fill")
                                    Text(l10n.downloadFolderButton)
                                        .fontWeight(.semibold)
                                        .lineLimit(1)
                                }
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.85))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            .disabled(vm.isUSBTaskBusy)
                        }

                        // Allow making XISO from current folder when it's a .data SVOD folder, contains GOD (.data/00007000), or loose game folder (not DLC/System)
                        if vm.currentUSBFolderHasData0000 || vm.usbItems.contains(where: { $0.canConvertToXISO }) || !vm.currentUSBFolderIsDLCOrSystem {
                            Button {
                                vm.createXISOFromCurrentUSBFolder(
                                    savedLabel: l10n.savedOnIphoneLabel,
                                    cancelledLabel: godL10n.cancelledStatus,
                                    validBadge: godL10n.validXisoBadge
                                )
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "opticaldisc.fill")
                                    Text(l10n.createFromFolderButton)
                                        .fontWeight(.semibold)
                                        .lineLimit(1)
                                }
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(xboxGreen)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            .disabled(vm.isUSBTaskBusy)
                        }
                    }
                }
                .padding(12)
                .background(cardBg)
            }
        }
    }

    @ViewBuilder
    private func usbDirectoryRow(_ item: USBDirectoryItem) -> some View {
        HStack(spacing: 10) {
            // Left Icon
            Image(
                systemName: item.canConvertToXISO
                    ? "opticaldisc.fill"
                    : (item.isDirectory
                        ? (item.isDLCOrDownloadOnly ? "shippingbox.fill" : "folder.fill")
                        : (item.isDLCOrDownloadOnly ? "shippingbox.fill" : "doc.fill"))
            )
            .font(.title3)
            .foregroundColor(
                item.canConvertToXISO
                    ? .green
                    : (item.isDLCOrDownloadOnly ? .cyan : (item.isDirectory ? .green : .secondary))
            )
            .frame(width: 26)

            // Middle Info (Title + Xbox 360 Category + Size)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.displayTitle.isEmpty ? item.name : item.displayTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)

                if !item.displayTitle.isEmpty && item.displayTitle != item.name {
                    Text(item.name)
                        .font(.caption2.monospaced())
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }

                HStack(spacing: 6) {
                    if !item.categoryLabel.isEmpty {
                        Text(item.categoryLabel)
                            .font(.caption2.weight(.medium))
                            .foregroundColor(item.isDLCOrDownloadOnly ? .cyan : .green)
                    }
                    if item.isHidden {
                        Text("HIDDEN")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.orange.opacity(0.25))
                            .foregroundColor(.orange)
                            .cornerRadius(4)
                    }
                }

                if item.sizeBytes > 0 {
                    Text(
                        item.godChunkCount > 0
                            ? "\(item.godChunkCount) chunks · \(ByteCountFormatter.string(fromByteCount: Int64(item.sizeBytes), countStyle: .file))"
                            : ByteCountFormatter.string(fromByteCount: Int64(item.sizeBytes), countStyle: .file)
                    )
                    .font(.caption2.monospaced())
                    .foregroundColor(.gray)
                }
            }

            Spacer(minLength: 4)

            // Right Action Buttons: Selective XISO (for GOD/Installed Disc) + Direct Download (for DLCs / Files / Folders)
            HStack(spacing: 8) {
                if item.canConvertToXISO {
                    Button {
                        let title = item.displayTitle.isEmpty ? item.name : item.displayTitle
                        vm.convertGodDirToXISO(
                            dataDirPath: item.godDataPath,
                            suggestedTitle: title,
                            chunkCount: max(1, item.godChunkCount),
                            savedLabel: l10n.savedOnIphoneLabel,
                            cancelledLabel: godL10n.cancelledStatus,
                            validBadge: godL10n.validXisoBadge
                        )
                    } label: {
                        Text(l10n.convertToXisoButton)
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .padding(.vertical, 7)
                            .padding(.horizontal, 10)
                            .background(xboxGreen)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .disabled(vm.isUSBTaskBusy)
                }

                // Direct Download button for every file & folder (essential for DLCs, Title Updates, XBLA, Saves!)
                Button {
                    let title = item.displayTitle.isEmpty ? item.name : item.displayTitle
                    vm.downloadUSBItemToiPhone(
                        srcPath: item.fullPath,
                        displayName: title,
                        savedLabel: l10n.savedOnIphoneLabel
                    )
                } label: {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.title3)
                        .foregroundColor(.cyan)
                }
                .buttonStyle(.plain)
                .disabled(vm.isUSBTaskBusy)

                if item.isDirectory {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            if item.isDirectory {
                vm.navigateUSB(to: item.fullPath)
            } else {
                let title = item.displayTitle.isEmpty ? item.name : item.displayTitle
                vm.downloadUSBItemToiPhone(
                    srcPath: item.fullPath,
                    displayName: title,
                    savedLabel: l10n.savedOnIphoneLabel
                )
            }
        }
    }

    // MARK: - Extract Tab Subviews

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "opticaldisc.fill")
                .font(.system(size: 64))
                .foregroundColor(.green)

            Text(l10n.emptyTitle)
                .font(.title2.bold())
                .foregroundColor(.white)

            Text(l10n.emptySubtitle)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button {
                triggerIsoPicker()
            } label: {
                HStack {
                    Image(systemName: "folder.badge.plus")
                    Text(l10n.openIsoButton)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.vertical, 14)
                .padding(.horizontal, 28)
                .background(xboxGreen)
                .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var extractionProgressView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(vm.progressCurrentFile)
                    .font(.caption.monospaced())
                    .foregroundColor(.green)
                    .lineLimit(1)
                Spacer()
                Text("\(vm.progressProcessed) / \(vm.progressTotal)")
                    .font(.caption.monospaced())
                    .foregroundColor(.white)
            }
            ProgressView(
                value: Double(vm.progressProcessed),
                total: Double(max(1, vm.progressTotal))
            )
            .tint(.green)
        }
        .padding(12)
        .background(Color.black.opacity(0.4))
    }

    private var volumeHeaderBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(vm.titleName)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text("ID: \(vm.titleID) · \(vm.totalFiles) \(l10n.filesCountLabel) · \(ByteCountFormatter.string(fromByteCount: Int64(vm.totalBytes), countStyle: .file))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                Toggle("Patch .XBE", isOn: $vm.patchXbe)
                    .labelsHidden()
                    .tint(.green)
            }
            TextField(l10n.searchFilesPlaceholder, text: $vm.searchQuery)
                .textFieldStyle(.roundedBorder)
        }
        .padding(12)
        .background(cardBg)
    }

    private var breadcrumbBar: some View {
        HStack {
            if vm.currentDirectory != "/" {
                Button {
                    let comps = vm.currentDirectory.split(separator: "/")
                    if comps.count <= 1 {
                        vm.currentDirectory = "/"
                    } else {
                        vm.currentDirectory = "/" + comps.dropLast().joined(separator: "/")
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text(l10n.backButton)
                    }
                    .font(.caption.bold())
                    .foregroundColor(.green)
                }
            }
            Text(vm.currentDirectory)
                .font(.caption.monospaced())
                .foregroundColor(.gray)
                .lineLimit(1)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var fileListView: some View {
        List(vm.visibleItems) { item in
            HStack(spacing: 12) {
                Image(
                    systemName: item.isDirectory
                        ? "folder.fill"
                        : (item.name.lowercased().hasSuffix(".xbe") || item.name.lowercased().hasSuffix(".xex")
                            ? "terminal.fill"
                            : "doc.fill")
                )
                .foregroundColor(item.isDirectory ? .green : .secondary)
                .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                    Text(
                        item.isDirectory
                            ? "\(l10n.folderLabel) · \(l10n.sectorLabel) \(item.startSector)"
                            : "\(ByteCountFormatter.string(fromByteCount: Int64(item.sizeBytes), countStyle: .file)) · \(l10n.sectorLabel) \(item.startSector)"
                    )
                    .font(.caption2.monospaced())
                    .foregroundColor(.gray)
                }
                Spacer()

                if item.isDirectory {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                } else {
                    Button {
                        vm.extractSingle(item)
                    } label: {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.title3)
                            .foregroundColor(.green)
                    }
                    .buttonStyle(.plain)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if item.isDirectory {
                    vm.currentDirectory = item.path
                } else {
                    vm.extractSingle(item)
                }
            }
            .listRowBackground(cardBg)
        }
        .listStyle(.plain)
    }

    private var bottomToolbar: some View {
        VStack(spacing: 8) {
            if !vm.statusMessage.isEmpty {
                HStack {
                    Text(vm.statusMessage)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    Spacer()
                    if vm.exportURL != nil {
                        Button(l10n.saveToFilesButton) {
                            vm.exportCurrentFileToFiles()
                        }
                        .font(.caption.bold())
                        .foregroundColor(.green)
                    }
                }
            }
            HStack(spacing: 10) {
                Button {
                    vm.extractAllToFolder()
                } label: {
                    HStack {
                        if vm.isExtracting {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "square.and.arrow.down.on.square.fill")
                        }
                        Text(l10n.extractAllButton)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(xboxGreen)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(vm.isExtracting)

                if vm.exportURL != nil && !vm.isExtracting {
                    Button {
                        vm.shareCurrentFile()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.headline)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 16)
                            .background(Color.white.opacity(0.1))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
            }
        }
        .padding(12)
        .background(cardBg)
    }
}
