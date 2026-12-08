-- Central UI translations, stable error codes and diagnostic reports.
return function(MiniBlock)
    local catalog = {
        ["action_settings"] = {
            ["en"] = "Actions",
            ["zh-cn"] = "操作管理",
            ["ja"] = "操作",
            ["ko"] = "작업",
            ["fr"] = "Actions",
            ["de"] = "Aktionen",
            ["es"] = "Acciones",
            ["ru"] = "Действия",
        },
        ["all_enabled"] = {
            ["en"] = "All capsule fields enabled",
            ["zh-cn"] = "状态全开",
            ["ja"] = "全項目を有効化",
            ["ko"] = "모든 항목 활성화",
            ["fr"] = "Tous les champs activés",
            ["de"] = "Alle Felder aktiviert",
            ["es"] = "Todos los campos activados",
            ["ru"] = "Все поля включены",
        },
        ["appearance"] = {
            ["en"] = "Appearance",
            ["zh-cn"] = "外观设置",
            ["ja"] = "外観",
            ["ko"] = "모양",
            ["fr"] = "Apparence",
            ["de"] = "Aussehen",
            ["es"] = "Apariencia",
            ["ru"] = "Внешний вид",
        },
        ["appearance_settings"] = {
            ["en"] = "Appearance",
            ["zh-cn"] = "外观设置",
            ["ja"] = "外観設定",
            ["ko"] = "모양 설정",
            ["fr"] = "Apparence",
            ["de"] = "Aussehen",
            ["es"] = "Apariencia",
            ["ru"] = "Внешний вид",
        },
        ["auto_copy"] = {
            ["en"] = "Auto-copy errors",
            ["zh-cn"] = "自动复制",
            ["ja"] = "エラーを自動コピー",
            ["ko"] = "오류 자동 복사",
            ["fr"] = "Copie auto des erreurs",
            ["de"] = "Fehler automatisch kopieren",
            ["es"] = "Copiar errores automáticamente",
            ["ru"] = "Автокопирование ошибок",
        },
        ["button_sample"] = {
            ["en"] = "Sample button",
            ["zh-cn"] = "示例按钮",
            ["ja"] = "サンプルボタン",
            ["ko"] = "예시 버튼",
            ["fr"] = "Bouton exemple",
            ["de"] = "Beispielbutton",
            ["es"] = "Botón de ejemplo",
            ["ru"] = "Пример кнопки",
        },
        ["cancel"] = {
            ["en"] = "Cancel",
            ["zh-cn"] = "取消操作",
            ["ja"] = "キャンセル",
            ["ko"] = "취소",
            ["fr"] = "Annuler",
            ["de"] = "Abbrechen",
            ["es"] = "Cancelar",
            ["ru"] = "Отмена",
        },
        ["capsule_settings"] = {
            ["en"] = "MiniBlock settings",
            ["zh-cn"] = "胶囊设置",
            ["ja"] = "カプセル設定",
            ["ko"] = "캡슐 설정",
            ["fr"] = "Réglages de la capsule",
            ["de"] = "Kapsel-Einstellungen",
            ["es"] = "Ajustes de cápsula",
            ["ru"] = "Настройки капсулы",
        },
        ["capsule_text_color"] = {
            ["en"] = "Text color",
            ["zh-cn"] = "文本颜色",
            ["ja"] = "テキスト色",
            ["ko"] = "텍스트 색상",
            ["fr"] = "Couleur du texte",
            ["de"] = "Textfarbe",
            ["es"] = "Color del texto",
            ["ru"] = "Цвет текста",
        },
        ["capsule_value_color"] = {
            ["en"] = "Value color",
            ["zh-cn"] = "数值颜色",
            ["ja"] = "数値色",
            ["ko"] = "값 색상",
            ["fr"] = "Couleur des valeurs",
            ["de"] = "Wertfarbe",
            ["es"] = "Color del valor",
            ["ru"] = "Цвет значений",
        },
        ["clipboard_unavailable"] = {
            ["en"] = "Clipboard API unavailable. The report remains in GetErrors().",
            ["zh-cn"] = "剪贴板不可用，报告仍在 GetErrors()。",
            ["ja"] = "クリップボードが使えません。GetErrors() に残ります。",
            ["ko"] = "클립보드를 사용할 수 없습니다. GetErrors()에 남아 있습니다.",
            ["fr"] = "Presse-papiers indisponible. Le rapport reste dans GetErrors().",
            ["de"] = "Zwischenablage nicht verfügbar. Bericht bleibt in GetErrors().",
            ["es"] = "Portapapeles no disponible. El informe queda en GetErrors().",
            ["ru"] = "Буфер обмена недоступен. Отчёт остаётся в GetErrors().",
        },
        ["close"] = {
            ["en"] = "Close",
            ["zh-cn"] = "关闭界面",
            ["ja"] = "閉じる",
            ["ko"] = "닫기",
            ["fr"] = "Fermer",
            ["de"] = "Schließen",
            ["es"] = "Cerrar",
            ["ru"] = "Закрыть",
        },
        ["confirm_action"] = {
            ["en"] = "Confirm",
            ["zh-cn"] = "确认执行",
            ["ja"] = "実行",
            ["ko"] = "실행",
            ["fr"] = "Confirmer",
            ["de"] = "Bestätigen",
            ["es"] = "Confirmar",
            ["ru"] = "Подтвердить",
        },
        ["confirm_dialog"] = {
            ["en"] = "Confirm dialog",
            ["zh-cn"] = "确认弹窗",
            ["ja"] = "確認ダイアログ",
            ["ko"] = "확인 대화상자",
            ["fr"] = "Boîte de confirmation",
            ["de"] = "Bestätigungsdialog",
            ["es"] = "Diálogo de confirmación",
            ["ru"] = "Диалог подтверждения",
        },
        ["confirm_done"] = {
            ["en"] = "Confirmed.",
            ["zh-cn"] = "确认完成",
            ["ja"] = "完了",
            ["ko"] = "완료",
            ["fr"] = "Confirmé",
            ["de"] = "Bestätigt",
            ["es"] = "Confirmado",
            ["ru"] = "Подтверждено",
        },
        ["confirm_message"] = {
            ["en"] = "This action cannot be undone.",
            ["zh-cn"] = "此操作不可撤销。",
            ["ja"] = "この操作は元に戻せません",
            ["ko"] = "이 작업은 되돌릴 수 없습니다",
            ["fr"] = "Cette action est irréversible.",
            ["de"] = "Diese Aktion kann nicht rückgängig gemacht werden.",
            ["es"] = "Esta acción no se puede deshacer.",
            ["ru"] = "Это действие нельзя отменить.",
        },
        ["confirm_title"] = {
            ["en"] = "Confirm action",
            ["zh-cn"] = "确认操作",
            ["ja"] = "確認",
            ["ko"] = "확인",
            ["fr"] = "Confirmer",
            ["de"] = "Bestätigen",
            ["es"] = "Confirmar",
            ["ru"] = "Подтвердить",
        },
        ["console_opened"] = {
            ["en"] = "Console opened",
            ["zh-cn"] = "控制台已开",
            ["ja"] = "コンソールを開きました",
            ["ko"] = "콘솔 열림",
            ["fr"] = "Console ouverte",
            ["de"] = "Konsole geöffnet",
            ["es"] = "Consola abierta",
            ["ru"] = "Консоль открыта",
        },
        ["console_unavailable"] = {
            ["en"] = "Console unavailable",
            ["zh-cn"] = "控制台不可",
            ["ja"] = "コンソール不可",
            ["ko"] = "콘솔 사용 불가",
            ["fr"] = "Console indisponible",
            ["de"] = "Konsole nicht verfügbar",
            ["es"] = "Consola no disponible",
            ["ru"] = "Консоль недоступна",
        },
        ["control_radius"] = {
            ["en"] = "Control radius",
            ["zh-cn"] = "按钮圆角",
            ["ja"] = "ボタン角丸",
            ["ko"] = "버튼 반경",
            ["fr"] = "Arrondi bouton",
            ["de"] = "Button-Radius",
            ["es"] = "Radio de botón",
            ["ru"] = "Радиус кнопки",
        },
        ["copied"] = {
            ["en"] = "Error report copied.",
            ["zh-cn"] = "复制成功",
            ["ja"] = "コピーしました",
            ["ko"] = "복사됨",
            ["fr"] = "Copié",
            ["de"] = "Kopiert",
            ["es"] = "Copiado",
            ["ru"] = "Скопировано",
        },
        ["copy"] = {
            ["en"] = "Copy",
            ["zh-cn"] = "复制",
            ["ja"] = "コピー",
            ["ko"] = "복사",
            ["fr"] = "Copier",
            ["de"] = "Kopieren",
            ["es"] = "Copiar",
            ["ru"] = "Копировать",
        },
        ["copy_error"] = {
            ["en"] = "Copy last error",
            ["zh-cn"] = "复制错误",
            ["ja"] = "最後のエラーをコピー",
            ["ko"] = "마지막 오류 복사",
            ["fr"] = "Copier la dernière erreur",
            ["de"] = "Letzten Fehler kopieren",
            ["es"] = "Copiar último error",
            ["ru"] = "Копировать последнюю ошибку",
        },
        ["copy_player_info"] = {
            ["en"] = "Copy player info",
            ["zh-cn"] = "复制资料",
            ["ja"] = "プレイヤー情報をコピー",
            ["ko"] = "플레이어 정보 복사",
            ["fr"] = "Copier les infos joueur",
            ["de"] = "Spielerinfo kopieren",
            ["es"] = "Copiar info del jugador",
            ["ru"] = "Копировать данные игрока",
        },
        ["corner_radius"] = {
            ["en"] = "Window radius",
            ["zh-cn"] = "窗口圆角",
            ["ja"] = "角丸",
            ["ko"] = "모서리 반경",
            ["fr"] = "Arrondi",
            ["de"] = "Eckenradius",
            ["es"] = "Radio de esquina",
            ["ru"] = "Радиус углов",
        },
        ["custom_dialog"] = {
            ["en"] = "Custom dialog",
            ["zh-cn"] = "高级弹窗",
            ["ja"] = "カスタムダイアログ",
            ["ko"] = "사용자 대화상자",
            ["fr"] = "Boîte personnalisée",
            ["de"] = "Eigener Dialog",
            ["es"] = "Diálogo personalizado",
            ["ru"] = "Свой диалог",
        },
        ["danger_action"] = {
            ["en"] = "Danger action",
            ["zh-cn"] = "危险操作",
            ["ja"] = "危険な操作",
            ["ko"] = "위험 작업",
            ["fr"] = "Action dangereuse",
            ["de"] = "Gefährliche Aktion",
            ["es"] = "Acción peligrosa",
            ["ru"] = "Опасное действие",
        },
        ["defaults_preview"] = {
            ["en"] = "Defaults applied",
            ["zh-cn"] = "默认已用",
            ["ja"] = "既定を適用",
            ["ko"] = "기본값 적용",
            ["fr"] = "Défauts appliqués",
            ["de"] = "Standardwerte",
            ["es"] = "Valores por defecto",
            ["ru"] = "По умолчанию",
        },
        ["destroy_panel"] = {
            ["en"] = "Destroy panel",
            ["zh-cn"] = "销毁面板",
            ["ja"] = "パネルを破棄",
            ["ko"] = "패널 제거",
            ["fr"] = "Détruire le panneau",
            ["de"] = "Panel zerstören",
            ["es"] = "Destruir panel",
            ["ru"] = "Уничтожить панель",
        },
        ["display"] = {
            ["en"] = "Display",
            ["zh-cn"] = "屏幕适配",
            ["ja"] = "画面",
            ["ko"] = "화면",
            ["fr"] = "Affichage",
            ["de"] = "Anzeige",
            ["es"] = "Pantalla",
            ["ru"] = "Экран",
        },
        ["divider_preview"] = {
            ["en"] = "Divider",
            ["zh-cn"] = "分隔线条",
            ["ja"] = "区切り線",
            ["ko"] = "구분선",
            ["fr"] = "Séparateur",
            ["de"] = "Trennlinie",
            ["es"] = "Separador",
            ["ru"] = "Разделитель",
        },
        ["enable_all"] = {
            ["en"] = "Enable all fields",
            ["zh-cn"] = "一键全开",
            ["ja"] = "全項目を有効化",
            ["ko"] = "모든 항목 활성화",
            ["fr"] = "Tout activer",
            ["de"] = "Alle aktivieren",
            ["es"] = "Activar todo",
            ["ru"] = "Включить всё",
        },
        ["enabled_features"] = {
            ["en"] = "Enabled features",
            ["zh-cn"] = "启用功能",
            ["ja"] = "有効な機能",
            ["ko"] = "활성화된 기능",
            ["fr"] = "Fonctions activées",
            ["de"] = "Aktive Funktionen",
            ["es"] = "Funciones activas",
            ["ru"] = "Включённые функции",
        },
        ["features"] = {
            ["en"] = "Features",
            ["zh-cn"] = "快捷功能",
            ["ja"] = "機能",
            ["ko"] = "기능",
            ["fr"] = "Fonctions",
            ["de"] = "Funktionen",
            ["es"] = "Funciones",
            ["ru"] = "Функции",
        },
        ["header_height"] = {
            ["en"] = "Header height",
            ["zh-cn"] = "标题高度",
            ["ja"] = "ヘッダー高さ",
            ["ko"] = "헤더 높이",
            ["fr"] = "Hauteur d'en-tête",
            ["de"] = "Kopfzeilenhöhe",
            ["es"] = "Alto del encabezado",
            ["ru"] = "Высота заголовка",
        },
        ["hide"] = {
            ["en"] = "Hide",
            ["zh-cn"] = "隐藏界面",
            ["ja"] = "非表示",
            ["ko"] = "숨기기",
            ["fr"] = "Masquer",
            ["de"] = "Ausblenden",
            ["es"] = "Ocultar",
            ["ru"] = "Скрыть",
        },
        ["hud"] = {
            ["en"] = "Feature status panel",
            ["zh-cn"] = "功能面板",
            ["ja"] = "ステータスパネル",
            ["ko"] = "상태 패널",
            ["fr"] = "Panneau d'état",
            ["de"] = "Statusleiste",
            ["es"] = "Panel de estado",
            ["ru"] = "Панель состояния",
        },
        ["hud_position"] = {
            ["en"] = "Status panel position",
            ["zh-cn"] = "面板位置",
            ["ja"] = "パネル位置",
            ["ko"] = "패널 위치",
            ["fr"] = "Position du panneau",
            ["de"] = "Panelposition",
            ["es"] = "Posición del panel",
            ["ru"] = "Позиция панели",
        },
        ["input_hint"] = {
            ["en"] = "Type and press Enter",
            ["zh-cn"] = "输入回车",
            ["ja"] = "入力してEnter",
            ["ko"] = "입력 후 Enter",
            ["fr"] = "Saisir puis Entrée",
            ["de"] = "Eingeben + Enter",
            ["es"] = "Escribe y pulsa Enter",
            ["ru"] = "Введите и нажмите Enter",
        },
        ["invalid_layout"] = {
            ["en"] = "Invalid notification layout.",
            ["zh-cn"] = "布局无效",
            ["ja"] = "無効なレイアウト",
            ["ko"] = "잘못된 레이아웃",
            ["fr"] = "Disposition invalide",
            ["de"] = "Ungültiges Layout",
            ["es"] = "Diseño no válido",
            ["ru"] = "Неверная раскладка",
        },
        ["item_spacing"] = {
            ["en"] = "Button gap",
            ["zh-cn"] = "按钮间距",
            ["ja"] = "間隔",
            ["ko"] = "간격",
            ["fr"] = "Espacement",
            ["de"] = "Abstand",
            ["es"] = "Espaciado",
            ["ru"] = "Интервал",
        },
        ["keybind_sample"] = {
            ["en"] = "Keybind",
            ["zh-cn"] = "按键绑定",
            ["ja"] = "キー割り当て",
            ["ko"] = "키 바인딩",
            ["fr"] = "Raccourci clavier",
            ["de"] = "Tastenbelegung",
            ["es"] = "Atajo de teclado",
            ["ru"] = "Горячая клавиша",
        },
        ["label_preview"] = {
            ["en"] = "Label preview",
            ["zh-cn"] = "标签预览",
            ["ja"] = "ラベル",
            ["ko"] = "라벨",
            ["fr"] = "Aperçu",
            ["de"] = "Vorschau",
            ["es"] = "Vista previa",
            ["ru"] = "Просмотр",
        },
        ["language"] = {
            ["en"] = "Language",
            ["zh-cn"] = "界面语言",
            ["ja"] = "言語",
            ["ko"] = "언어",
            ["fr"] = "Langue",
            ["de"] = "Sprache",
            ["es"] = "Idioma",
            ["ru"] = "Язык",
        },
        ["load_settings"] = {
            ["en"] = "Load settings",
            ["zh-cn"] = "加载设置",
            ["ja"] = "設定を読込",
            ["ko"] = "설정 불러오기",
            ["fr"] = "Charger",
            ["de"] = "Laden",
            ["es"] = "Cargar ajustes",
            ["ru"] = "Загрузить",
        },
        ["multi_dropdown"] = {
            ["en"] = "Multi dropdown",
            ["zh-cn"] = "多选下拉",
            ["ja"] = "複数選択",
            ["ko"] = "다중 선택",
            ["fr"] = "Sélection multiple",
            ["de"] = "Mehrfachauswahl",
            ["es"] = "Selección múltiple",
            ["ru"] = "Множественный выбор",
        },
        ["no_errors"] = {
            ["en"] = "No errors recorded.",
            ["zh-cn"] = "暂无错误",
            ["ja"] = "エラーなし",
            ["ko"] = "오류 없음",
            ["fr"] = "Aucune erreur",
            ["de"] = "Keine Fehler",
            ["es"] = "Sin errores",
            ["ru"] = "Ошибок нет",
        },
        ["note"] = {
            ["en"] = "Note",
            ["zh-cn"] = "备注说明",
            ["ja"] = "メモ",
            ["ko"] = "메모",
            ["fr"] = "Note",
            ["de"] = "Notiz",
            ["es"] = "Nota",
            ["ru"] = "Заметка",
        },
        ["notice"] = {
            ["en"] = "Notification",
            ["zh-cn"] = "系统通知",
            ["ja"] = "通知",
            ["ko"] = "알림",
            ["fr"] = "Notification",
            ["de"] = "Hinweis",
            ["es"] = "Notificación",
            ["ru"] = "Уведомление",
        },
        ["notification_bottom_center"] = {
            ["en"] = "Bottom center",
            ["zh-cn"] = "下方居中",
            ["ja"] = "下中央",
            ["ko"] = "하단 중앙",
            ["fr"] = "Bas centre",
            ["de"] = "Unten Mitte",
            ["es"] = "Centro inferior",
            ["ru"] = "Снизу по центру",
        },
        ["notification_center"] = {
            ["en"] = "Center",
            ["zh-cn"] = "居中显示",
            ["ja"] = "中央",
            ["ko"] = "중앙",
            ["fr"] = "Centre",
            ["de"] = "Mitte",
            ["es"] = "Centro",
            ["ru"] = "Центр",
        },
        ["notification_custom"] = {
            ["en"] = "Custom position",
            ["zh-cn"] = "自由位置",
            ["ja"] = "カスタム位置",
            ["ko"] = "사용자 위치",
            ["fr"] = "Position libre",
            ["de"] = "Freie Position",
            ["es"] = "Posición libre",
            ["ru"] = "Свободная позиция",
        },
        ["notification_top_center"] = {
            ["en"] = "Top center",
            ["zh-cn"] = "上方居中",
            ["ja"] = "上中央",
            ["ko"] = "상단 중앙",
            ["fr"] = "Haut centre",
            ["de"] = "Oben Mitte",
            ["es"] = "Centro superior",
            ["ru"] = "Сверху по центру",
        },
        ["off"] = {
            ["en"] = "OFF",
            ["zh-cn"] = "关闭状态",
            ["ja"] = "オフ",
            ["ko"] = "꺼짐",
            ["fr"] = "INACTIF",
            ["de"] = "AUS",
            ["es"] = "DESACTIVADO",
            ["ru"] = "ВЫКЛ",
        },
        ["on"] = {
            ["en"] = "ON",
            ["zh-cn"] = "开启状态",
            ["ja"] = "オン",
            ["ko"] = "켜짐",
            ["fr"] = "ACTIF",
            ["de"] = "AN",
            ["es"] = "ACTIVADO",
            ["ru"] = "ВКЛ",
        },
        ["opacity"] = {
            ["en"] = "Transparency",
            ["zh-cn"] = "透明程度",
            ["ja"] = "透明度",
            ["ko"] = "투명도",
            ["fr"] = "Transparence",
            ["de"] = "Transparenz",
            ["es"] = "Transparencia",
            ["ru"] = "Прозрачность",
        },
        ["open_console"] = {
            ["en"] = "Open console",
            ["zh-cn"] = "打开控制台",
            ["ja"] = "コンソールを開く",
            ["ko"] = "콘솔 열기",
            ["fr"] = "Ouvrir la console",
            ["de"] = "Konsole öffnen",
            ["es"] = "Abrir consola",
            ["ru"] = "Открыть консоль",
        },
        ["player_info_copied"] = {
            ["en"] = "Player info copied.",
            ["zh-cn"] = "复制成功",
            ["ja"] = "コピーしました",
            ["ko"] = "복사됨",
            ["fr"] = "Copié",
            ["de"] = "Kopiert",
            ["es"] = "Copiado",
            ["ru"] = "Скопировано",
        },
        ["popup_duration"] = {
            ["en"] = "Duration (seconds)",
            ["zh-cn"] = "显示时长",
            ["ja"] = "表示時間（秒）",
            ["ko"] = "표시 시간(초)",
            ["fr"] = "Durée (secondes)",
            ["de"] = "Dauer (Sekunden)",
            ["es"] = "Duración (segundos)",
            ["ru"] = "Длительность (секунды)",
        },
        ["popup_height"] = {
            ["en"] = "Popup height",
            ["zh-cn"] = "弹窗高度",
            ["ja"] = "ポップアップ高さ",
            ["ko"] = "팝업 높이",
            ["fr"] = "Hauteur du popup",
            ["de"] = "Popup-Höhe",
            ["es"] = "Alto del popup",
            ["ru"] = "Высота окна",
        },
        ["popup_position"] = {
            ["en"] = "Popup position",
            ["zh-cn"] = "弹窗位置",
            ["ja"] = "ポップアップ位置",
            ["ko"] = "팝업 위치",
            ["fr"] = "Position du popup",
            ["de"] = "Popup-Position",
            ["es"] = "Posición del popup",
            ["ru"] = "Позиция окна",
        },
        ["popup_size"] = {
            ["en"] = "Popup size and duration",
            ["zh-cn"] = "弹窗尺寸",
            ["ja"] = "ポップアップのサイズと時間",
            ["ko"] = "팝업 크기 및 시간",
            ["fr"] = "Taille et durée du popup",
            ["de"] = "Popup-Größe und Dauer",
            ["es"] = "Tamaño y duración del popup",
            ["ru"] = "Размер и длительность окна",
        },
        ["popup_width"] = {
            ["en"] = "Popup width",
            ["zh-cn"] = "弹窗宽度",
            ["ja"] = "ポップアップ幅",
            ["ko"] = "팝업 너비",
            ["fr"] = "Largeur du popup",
            ["de"] = "Popup-Breite",
            ["es"] = "Ancho del popup",
            ["ru"] = "Ширина окна",
        },
        ["ready"] = {
            ["en"] = "Hold a toggle to pin a shortcut. Tap Settings for details.",
            ["zh-cn"] = "长按收藏 · 点开设置",
            ["ja"] = "長押しで固定・設定をタップ",
            ["ko"] = "길게 눌러 고정 · 설정 열기",
            ["fr"] = "Maintien pour épingler · Paramètres",
            ["de"] = "Halten zum Anheften · Einstellungen",
            ["es"] = "Mantén para fijar · Ajustes",
            ["ru"] = "Удерживайте для закрепления · Настройки",
        },
        ["reduced_motion"] = {
            ["en"] = "Reduce motion",
            ["zh-cn"] = "减少动画",
            ["ja"] = "アニメーションを減らす",
            ["ko"] = "애니메이션 줄이기",
            ["fr"] = "Réduire les animations",
            ["de"] = "Animationen reduzieren",
            ["es"] = "Reducir animaciones",
            ["ru"] = "Меньше анимации",
        },
        ["reset_settings"] = {
            ["en"] = "Reset defaults",
            ["zh-cn"] = "恢复默认",
            ["ja"] = "既定に戻す",
            ["ko"] = "기본값 복원",
            ["fr"] = "Réinitialiser",
            ["de"] = "Zurücksetzen",
            ["es"] = "Restablecer",
            ["ru"] = "Сбросить",
        },
        ["restore"] = {
            ["en"] = "Restore",
            ["zh-cn"] = "恢复界面",
            ["ja"] = "復元",
            ["ko"] = "복원",
            ["fr"] = "Restaurer",
            ["de"] = "Wiederherstellen",
            ["es"] = "Restaurar",
            ["ru"] = "Восстановить",
        },
        ["rich_text_demo"] = {
            ["en"] = "**Bold** · ~~Strike~~ · [color=#FF5555]Color[/color]",
            ["zh-cn"] = "**粗体** · ~~删除线~~ · [color=#FF5555]彩色[/color]",
            ["ja"] = "**太字** · ~~取消線~~ · [color=#FF5555]色[/color]",
            ["ko"] = "**굵게** · ~~취소선~~ · [color=#FF5555]색상[/color]",
            ["fr"] = "**Gras** · ~~Barré~~ · [color=#FF5555]Couleur[/color]",
            ["de"] = "**Fett** · ~~Durchgestrichen~~ · [color=#FF5555]Farbe[/color]",
            ["es"] = "**Negrita** · ~~Tachado~~ · [color=#FF5555]Color[/color]",
            ["ru"] = "**Жирный** · ~~Зачёркнуто~~ · [color=#FF5555]Цвет[/color]",
        },
        ["row_height"] = {
            ["en"] = "Row height",
            ["zh-cn"] = "按钮高度",
            ["ja"] = "行の高さ",
            ["ko"] = "행 높이",
            ["fr"] = "Hauteur de ligne",
            ["de"] = "Zeilenhöhe",
            ["es"] = "Alto de fila",
            ["ru"] = "Высота строки",
        },
        ["sample_feature"] = {
            ["en"] = "Sample feature",
            ["zh-cn"] = "示例功能",
            ["ja"] = "サンプル機能",
            ["ko"] = "예시 기능",
            ["fr"] = "Fonction d'exemple",
            ["de"] = "Beispielfunktion",
            ["es"] = "Función de ejemplo",
            ["ru"] = "Пример функции",
        },
        ["save"] = {
            ["en"] = "Save settings",
            ["zh-cn"] = "保存设置",
            ["ja"] = "設定を保存",
            ["ko"] = "설정 저장",
            ["fr"] = "Enregistrer",
            ["de"] = "Einstellungen speichern",
            ["es"] = "Guardar ajustes",
            ["ru"] = "Сохранить настройки",
        },
        ["saved"] = {
            ["en"] = "Settings saved.",
            ["zh-cn"] = "保存成功",
            ["ja"] = "保存しました",
            ["ko"] = "저장됨",
            ["fr"] = "Enregistré",
            ["de"] = "Gespeichert",
            ["es"] = "Guardado",
            ["ru"] = "Сохранено",
        },
        ["scale"] = {
            ["en"] = "UI scale",
            ["zh-cn"] = "界面缩放",
            ["ja"] = "UIスケール",
            ["ko"] = "UI 크기",
            ["fr"] = "Échelle UI",
            ["de"] = "UI-Skalierung",
            ["es"] = "Escala UI",
            ["ru"] = "Масштаб UI",
        },
        ["second_feature"] = {
            ["en"] = "Another feature",
            ["zh-cn"] = "第二功能",
            ["ja"] = "別の機能",
            ["ko"] = "다른 기능",
            ["fr"] = "Autre fonction",
            ["de"] = "Weitere Funktion",
            ["es"] = "Otra función",
            ["ru"] = "Другая функция",
        },
        ["second_panel"] = {
            ["en"] = "Additional panel",
            ["zh-cn"] = "附加面板",
            ["ja"] = "追加パネル",
            ["ko"] = "추가 패널",
            ["fr"] = "Panneau supplémentaire",
            ["de"] = "Zusätzliches Panel",
            ["es"] = "Panel adicional",
            ["ru"] = "Доп. панель",
        },
        ["section_advanced"] = {
            ["en"] = "### Advanced",
            ["zh-cn"] = "### 高级组件",
            ["ja"] = "### 詳細",
            ["ko"] = "### 고급",
            ["fr"] = "### Avancé",
            ["de"] = "### Erweitert",
            ["es"] = "### Avanzado",
            ["ru"] = "### Дополнительно",
        },
        ["section_appearance"] = {
            ["en"] = "### Appearance",
            ["zh-cn"] = "### 外观设置",
            ["ja"] = "### 外観",
            ["ko"] = "### 모양",
            ["fr"] = "### Apparence",
            ["de"] = "### Aussehen",
            ["es"] = "### Apariencia",
            ["ru"] = "### Внешний вид",
        },
        ["section_basic"] = {
            ["en"] = "### Basics",
            ["zh-cn"] = "### 基础控件",
            ["ja"] = "### 基本",
            ["ko"] = "### 기본",
            ["fr"] = "### Base",
            ["de"] = "### Basis",
            ["es"] = "### Básico",
            ["ru"] = "### Основное",
        },
        ["section_behavior"] = {
            ["en"] = "### Behavior",
            ["zh-cn"] = "### 行为设置",
            ["ja"] = "### 動作",
            ["ko"] = "### 동작",
            ["fr"] = "### Comportement",
            ["de"] = "### Verhalten",
            ["es"] = "### Comportamiento",
            ["ru"] = "### Поведение",
        },
        ["section_choice"] = {
            ["en"] = "### Choices",
            ["zh-cn"] = "### 选择控件",
            ["ja"] = "### 選択",
            ["ko"] = "### 선택",
            ["fr"] = "### Choix",
            ["de"] = "### Auswahl",
            ["es"] = "### Opciones",
            ["ru"] = "### Выбор",
        },
        ["section_danger"] = {
            ["en"] = "### Danger zone",
            ["zh-cn"] = "### 危险操作",
            ["ja"] = "### 危険",
            ["ko"] = "### 위험",
            ["fr"] = "### Danger",
            ["de"] = "### Gefahr",
            ["es"] = "### Peligro",
            ["ru"] = "### Опасное",
        },
        ["section_interaction"] = {
            ["en"] = "### Interaction",
            ["zh-cn"] = "### 交互弹窗",
            ["ja"] = "### 操作",
            ["ko"] = "### 상호작용",
            ["fr"] = "### Interaction",
            ["de"] = "### Interaktion",
            ["es"] = "### Interacción",
            ["ru"] = "### Взаимодействие",
        },
        ["section_notifications"] = {
            ["en"] = "### Notifications",
            ["zh-cn"] = "### 通知演示",
            ["ja"] = "### 通知",
            ["ko"] = "### 알림",
            ["fr"] = "### Notifications",
            ["de"] = "### Benachrichtigungen",
            ["es"] = "### Notificaciones",
            ["ru"] = "### Уведомления",
        },
        ["section_shortcuts"] = {
            ["en"] = "### Shortcuts & config",
            ["zh-cn"] = "### 快捷配置",
            ["ja"] = "### ショートカット",
            ["ko"] = "### 단축키",
            ["fr"] = "### Raccourcis",
            ["de"] = "### Kurzaktionen",
            ["es"] = "### Atajos",
            ["ru"] = "### Действия",
        },
        ["selected_count"] = {
            ["en"] = "Selected",
            ["zh-cn"] = "已选数量",
            ["ja"] = "選択数",
            ["ko"] = "선택 수",
            ["fr"] = "Sélection",
            ["de"] = "Ausgewählt",
            ["es"] = "Seleccionados",
            ["ru"] = "Выбрано",
        },
        ["settings"] = {
            ["en"] = "Settings",
            ["zh-cn"] = "界面设置",
            ["ja"] = "設定",
            ["ko"] = "설정",
            ["fr"] = "Paramètres",
            ["de"] = "Einstellungen",
            ["es"] = "Ajustes",
            ["ru"] = "Настройки",
        },
        ["settings_loaded"] = {
            ["en"] = "Settings loaded",
            ["zh-cn"] = "设置载入",
            ["ja"] = "設定を読込済み",
            ["ko"] = "설정 불러옴",
            ["fr"] = "Paramètres chargés",
            ["de"] = "Einstellungen geladen",
            ["es"] = "Ajustes cargados",
            ["ru"] = "Настройки загружены",
        },
        ["shortcut_columns"] = {
            ["en"] = "Maximum columns",
            ["zh-cn"] = "最多列数",
            ["ja"] = "最大列",
            ["ko"] = "최대 열",
            ["fr"] = "Colonnes max",
            ["de"] = "Max. Spalten",
            ["es"] = "Columnas máx.",
            ["ru"] = "Макс. столбцов",
        },
        ["shortcut_fold"] = {
            ["en"] = "Fold shortcuts",
            ["zh-cn"] = "折叠面板",
            ["ja"] = "折りたたむ",
            ["ko"] = "접기",
            ["fr"] = "Replier",
            ["de"] = "Einklappen",
            ["es"] = "Plegar",
            ["ru"] = "Свернуть",
        },
        ["shortcut_height"] = {
            ["en"] = "Maximum height",
            ["zh-cn"] = "面板高度",
            ["ja"] = "パネル高さ",
            ["ko"] = "패널 높이",
            ["fr"] = "Hauteur panneau",
            ["de"] = "Panelhöhe",
            ["es"] = "Alto del panel",
            ["ru"] = "Высота панели",
        },
        ["shortcut_hint"] = {
            ["en"] = "Tap to switch · Hold to remove",
            ["zh-cn"] = "轻点切换 · 长按移除",
            ["ja"] = "タップで切替・長押しで削除",
            ["ko"] = "탭하여 전환 · 길게 눌러 삭제",
            ["fr"] = "Toucher pour changer · Maintenir pour retirer",
            ["de"] = "Tippen zum Umschalten · Halten zum Entfernen",
            ["es"] = "Toca para cambiar · Mantén para quitar",
            ["ru"] = "Нажмите для переключения · Удерживайте для удаления",
        },
        ["shortcut_layout"] = {
            ["en"] = "Shortcut layout",
            ["zh-cn"] = "快捷排版",
            ["ja"] = "ショートカット配置",
            ["ko"] = "단축키 배치",
            ["fr"] = "Disposition des raccourcis",
            ["de"] = "Kurzaktions-Layout",
            ["es"] = "Diseño de atajos",
            ["ru"] = "Раскладка действий",
        },
        ["shortcut_width"] = {
            ["en"] = "Panel width",
            ["zh-cn"] = "面板宽度",
            ["ja"] = "パネル幅",
            ["ko"] = "패널 너비",
            ["fr"] = "Largeur panneau",
            ["de"] = "Panelbreite",
            ["es"] = "Ancho del panel",
            ["ru"] = "Ширина панели",
        },
        ["shortcuts"] = {
            ["en"] = "Shortcuts",
            ["zh-cn"] = "快捷功能",
            ["ja"] = "ショートカット",
            ["ko"] = "단축키",
            ["fr"] = "Raccourcis",
            ["de"] = "Kurzaktionen",
            ["es"] = "Atajos",
            ["ru"] = "Быстрые действия",
        },
        ["show"] = {
            ["en"] = "Show",
            ["zh-cn"] = "显示界面",
            ["ja"] = "表示",
            ["ko"] = "표시",
            ["fr"] = "Afficher",
            ["de"] = "Anzeigen",
            ["es"] = "Mostrar",
            ["ru"] = "Показать",
        },
        ["status_basic"] = {
            ["en"] = "Basic fields",
            ["zh-cn"] = "基础显示",
            ["ja"] = "基本",
            ["ko"] = "기본",
            ["fr"] = "Base",
            ["de"] = "Basis",
            ["es"] = "Básico",
            ["ru"] = "Основные",
        },
        ["status_fields"] = {
            ["en"] = "Status fields",
            ["zh-cn"] = "状态字段",
            ["ja"] = "ステータス項目",
            ["ko"] = "상태 항목",
            ["fr"] = "Champs d'état",
            ["de"] = "Statusfelder",
            ["es"] = "Campos de estado",
            ["ru"] = "Поля состояния",
        },
        ["status_map"] = {
            ["en"] = "Map & server",
            ["zh-cn"] = "地图服务",
            ["ja"] = "マップ",
            ["ko"] = "맵",
            ["fr"] = "Carte",
            ["de"] = "Karte",
            ["es"] = "Mapa",
            ["ru"] = "Карта",
        },
        ["status_player"] = {
            ["en"] = "Player fields",
            ["zh-cn"] = "玩家信息",
            ["ja"] = "プレイヤー",
            ["ko"] = "플레이어",
            ["fr"] = "Joueur",
            ["de"] = "Spieler",
            ["es"] = "Jugador",
            ["ru"] = "Игрок",
        },
        ["status_system"] = {
            ["en"] = "System fields",
            ["zh-cn"] = "系统信息",
            ["ja"] = "システム",
            ["ko"] = "시스템",
            ["fr"] = "Système",
            ["de"] = "System",
            ["es"] = "Sistema",
            ["ru"] = "Система",
        },
        ["strength"] = {
            ["en"] = "Strength",
            ["zh-cn"] = "功能强度",
            ["ja"] = "強さ",
            ["ko"] = "강도",
            ["fr"] = "Intensité",
            ["de"] = "Stärke",
            ["es"] = "Intensidad",
            ["ru"] = "Сила",
        },
        ["stroke_width"] = {
            ["en"] = "Outline width",
            ["zh-cn"] = "描边粗细",
            ["ja"] = "枠線幅",
            ["ko"] = "테두리 두께",
            ["fr"] = "Épaisseur",
            ["de"] = "Rahmenbreite",
            ["es"] = "Grosor del borde",
            ["ru"] = "Толщина обводки",
        },
        ["style_preset"] = {
            ["en"] = "Style preset",
            ["zh-cn"] = "外观预设",
            ["ja"] = "スタイル",
            ["ko"] = "스타일",
            ["fr"] = "Style",
            ["de"] = "Stil",
            ["es"] = "Estilo",
            ["ru"] = "Стиль",
        },
        ["test_notice"] = {
            ["en"] = "Test notification",
            ["zh-cn"] = "测试通知",
            ["ja"] = "テスト通知",
            ["ko"] = "테스트 알림",
            ["fr"] = "Notification test",
            ["de"] = "Testhinweis",
            ["es"] = "Notificación de prueba",
            ["ru"] = "Тестовое уведомление",
        },
        ["text_size"] = {
            ["en"] = "Text size",
            ["zh-cn"] = "文字大小",
            ["ja"] = "文字サイズ",
            ["ko"] = "글자 크기",
            ["fr"] = "Taille du texte",
            ["de"] = "Textgröße",
            ["es"] = "Tamaño de texto",
            ["ru"] = "Размер текста",
        },
        ["theme"] = {
            ["en"] = "Theme",
            ["zh-cn"] = "主题样式",
            ["ja"] = "テーマ",
            ["ko"] = "테마",
            ["fr"] = "Thème",
            ["de"] = "Design",
            ["es"] = "Tema",
            ["ru"] = "Тема",
        },
        ["toggle_account"] = {
            ["en"] = "Account age",
            ["zh-cn"] = "账号年龄",
            ["ja"] = "アカウント年齢",
            ["ko"] = "계정 연령",
            ["fr"] = "Âge du compte",
            ["de"] = "Kontoalter",
            ["es"] = "Antigüedad",
            ["ru"] = "Возраст аккаунта",
        },
        ["toggle_clear_errors"] = {
            ["en"] = "Clear error count",
            ["zh-cn"] = "清零报错",
            ["ja"] = "エラー消去",
            ["ko"] = "오류 지우기",
            ["fr"] = "Effacer les erreurs",
            ["de"] = "Fehler löschen",
            ["es"] = "Borrar errores",
            ["ru"] = "Очистить ошибки",
        },
        ["toggle_creator"] = {
            ["en"] = "Creator",
            ["zh-cn"] = "地图作者",
            ["ja"] = "作者",
            ["ko"] = "제작자",
            ["fr"] = "Créateur",
            ["de"] = "Ersteller",
            ["es"] = "Creador",
            ["ru"] = "Автор",
        },
        ["toggle_device"] = {
            ["en"] = "Device",
            ["zh-cn"] = "设备类型",
            ["ja"] = "端末",
            ["ko"] = "기기",
            ["fr"] = "Appareil",
            ["de"] = "Gerät",
            ["es"] = "Dispositivo",
            ["ru"] = "Устройство",
        },
        ["toggle_errors"] = {
            ["en"] = "Errors",
            ["zh-cn"] = "错误数量",
            ["ja"] = "エラー数",
            ["ko"] = "오류 수",
            ["fr"] = "Erreurs",
            ["de"] = "Fehler",
            ["es"] = "Errores",
            ["ru"] = "Ошибки",
        },
        ["toggle_executor"] = {
            ["en"] = "Executor",
            ["zh-cn"] = "执行器名",
            ["ja"] = "実行環境",
            ["ko"] = "실행기",
            ["fr"] = "Exécuteur",
            ["de"] = "Executor",
            ["es"] = "Ejecutor",
            ["ru"] = "Исполнитель",
        },
        ["toggle_extra"] = {
            ["en"] = "Custom text",
            ["zh-cn"] = "附加文本",
            ["ja"] = "カスタムテキスト",
            ["ko"] = "사용자 텍스트",
            ["fr"] = "Texte personnalisé",
            ["de"] = "Eigener Text",
            ["es"] = "Texto personalizado",
            ["ru"] = "Свой текст",
        },
        ["toggle_fps"] = {
            ["en"] = "FPS",
            ["zh-cn"] = "帧率数值",
            ["ja"] = "FPS",
            ["ko"] = "FPS",
            ["fr"] = "FPS",
            ["de"] = "FPS",
            ["es"] = "FPS",
            ["ru"] = "FPS",
        },
        ["toggle_friends"] = {
            ["en"] = "Server contacts",
            ["zh-cn"] = "同服好友",
            ["ja"] = "フレンド",
            ["ko"] = "친구",
            ["fr"] = "Amis",
            ["de"] = "Freunde",
            ["es"] = "Amigos",
            ["ru"] = "Друзья",
        },
        ["toggle_game_id"] = {
            ["en"] = "Game Id",
            ["zh-cn"] = "游戏编号",
            ["ja"] = "ゲームID",
            ["ko"] = "게임 ID",
            ["fr"] = "ID du jeu",
            ["de"] = "Spiel-ID",
            ["es"] = "ID del juego",
            ["ru"] = "ID игры",
        },
        ["toggle_genre"] = {
            ["en"] = "Genre",
            ["zh-cn"] = "地图类型",
            ["ja"] = "ジャンル",
            ["ko"] = "장르",
            ["fr"] = "Genre",
            ["de"] = "Genre",
            ["es"] = "Género",
            ["ru"] = "Жанр",
        },
        ["toggle_health"] = {
            ["en"] = "Health",
            ["zh-cn"] = "生命状态",
            ["ja"] = "体力",
            ["ko"] = "체력",
            ["fr"] = "Santé",
            ["de"] = "Gesundheit",
            ["es"] = "Salud",
            ["ru"] = "Здоровье",
        },
        ["toggle_hint"] = {
            ["en"] = "Tap the right side for status settings.",
            ["zh-cn"] = "右侧打开设置",
            ["ja"] = "右側で状態設定",
            ["ko"] = "오른쪽에서 상태 설정",
            ["fr"] = "Touchez la droite pour les réglages",
            ["de"] = "Rechts für Statuseinstellungen",
            ["es"] = "Toca la derecha para ajustes",
            ["ru"] = "Справа — настройки статуса",
        },
        ["toggle_input"] = {
            ["en"] = "Input",
            ["zh-cn"] = "输入方式",
            ["ja"] = "入力",
            ["ko"] = "입력",
            ["fr"] = "Entrée",
            ["de"] = "Eingabe",
            ["es"] = "Entrada",
            ["ru"] = "Ввод",
        },
        ["toggle_job"] = {
            ["en"] = "Job ID",
            ["zh-cn"] = "工作编号",
            ["ja"] = "ジョブID",
            ["ko"] = "작업 ID",
            ["fr"] = "ID de session",
            ["de"] = "Job-ID",
            ["es"] = "ID de trabajo",
            ["ru"] = "ID задания",
        },
        ["toggle_joined"] = {
            ["en"] = "Joined",
            ["zh-cn"] = "累计加入",
            ["ja"] = "参加数",
            ["ko"] = "참가 수",
            ["fr"] = "Arrivées",
            ["de"] = "Beigetreten",
            ["es"] = "Entradas",
            ["ru"] = "Вошли",
        },
        ["toggle_left"] = {
            ["en"] = "Left",
            ["zh-cn"] = "累计退出",
            ["ja"] = "退出数",
            ["ko"] = "나간 수",
            ["fr"] = "Départs",
            ["de"] = "Verlassen",
            ["es"] = "Salidas",
            ["ru"] = "Вышли",
        },
        ["toggle_locale"] = {
            ["en"] = "Locale",
            ["zh-cn"] = "系统语言",
            ["ja"] = "地域",
            ["ko"] = "지역",
            ["fr"] = "Locale",
            ["de"] = "Locale",
            ["es"] = "Región",
            ["ru"] = "Локаль",
        },
        ["toggle_map_name"] = {
            ["en"] = "Map name",
            ["zh-cn"] = "地图名称",
            ["ja"] = "マップ名",
            ["ko"] = "맵 이름",
            ["fr"] = "Nom de la carte",
            ["de"] = "Kartenname",
            ["es"] = "Nombre del mapa",
            ["ru"] = "Название карты",
        },
        ["toggle_max_players"] = {
            ["en"] = "Max players",
            ["zh-cn"] = "最大玩家",
            ["ja"] = "最大人数",
            ["ko"] = "최대 인원",
            ["fr"] = "Joueurs max",
            ["de"] = "Max. Spieler",
            ["es"] = "Jugadores máx.",
            ["ru"] = "Макс. игроков",
        },
        ["toggle_member"] = {
            ["en"] = "Membership",
            ["zh-cn"] = "会员状态",
            ["ja"] = "メンバー",
            ["ko"] = "멤버십",
            ["fr"] = "Abonnement",
            ["de"] = "Mitgliedschaft",
            ["es"] = "Membresía",
            ["ru"] = "Подписка",
        },
        ["toggle_memory"] = {
            ["en"] = "Memory",
            ["zh-cn"] = "内存占用",
            ["ja"] = "メモリ",
            ["ko"] = "메모리",
            ["fr"] = "Mémoire",
            ["de"] = "Speicher",
            ["es"] = "Memoria",
            ["ru"] = "Память",
        },
        ["toggle_options"] = {
            ["en"] = "Status bar settings",
            ["zh-cn"] = "状态设置",
            ["ja"] = "ステータス設定",
            ["ko"] = "상태 설정",
            ["fr"] = "Réglages d'état",
            ["de"] = "Statuseinstellungen",
            ["es"] = "Ajustes de estado",
            ["ru"] = "Настройки состояния",
        },
        ["toggle_panel"] = {
            ["en"] = "Top status bar",
            ["zh-cn"] = "顶部状态",
            ["ja"] = "上部ステータス",
            ["ko"] = "상단 상태",
            ["fr"] = "Barre d'état",
            ["de"] = "Obere Statusleiste",
            ["es"] = "Barra de estado",
            ["ru"] = "Верхняя панель",
        },
        ["toggle_ping"] = {
            ["en"] = "Ping",
            ["zh-cn"] = "网络延迟",
            ["ja"] = "通信遅延",
            ["ko"] = "지연 시간",
            ["fr"] = "Latence",
            ["de"] = "Latenz",
            ["es"] = "Latencia",
            ["ru"] = "Задержка",
        },
        ["toggle_place"] = {
            ["en"] = "Place ID",
            ["zh-cn"] = "地图编号",
            ["ja"] = "プレイスID",
            ["ko"] = "플레이스 ID",
            ["fr"] = "ID de lieu",
            ["de"] = "Place-ID",
            ["es"] = "ID de lugar",
            ["ru"] = "ID места",
        },
        ["toggle_place_version"] = {
            ["en"] = "Place Version",
            ["zh-cn"] = "地图版本",
            ["ja"] = "マップ版",
            ["ko"] = "맵 버전",
            ["fr"] = "Version de la carte",
            ["de"] = "Kartenversion",
            ["es"] = "Versión del mapa",
            ["ru"] = "Версия карты",
        },
        ["toggle_platform"] = {
            ["en"] = "Platform",
            ["zh-cn"] = "运行平台",
            ["ja"] = "プラットフォーム",
            ["ko"] = "플랫폼",
            ["fr"] = "Plateforme",
            ["de"] = "Plattform",
            ["es"] = "Plataforma",
            ["ru"] = "Платформа",
        },
        ["toggle_player"] = {
            ["en"] = "Player",
            ["zh-cn"] = "玩家名称",
            ["ja"] = "プレイヤー",
            ["ko"] = "플레이어",
            ["fr"] = "Joueur",
            ["de"] = "Spieler",
            ["es"] = "Jugador",
            ["ru"] = "Игрок",
        },
        ["toggle_players"] = {
            ["en"] = "Players",
            ["zh-cn"] = "玩家数量",
            ["ja"] = "プレイヤー数",
            ["ko"] = "플레이어 수",
            ["fr"] = "Joueurs",
            ["de"] = "Spieler",
            ["es"] = "Jugadores",
            ["ru"] = "Игроки",
        },
        ["toggle_position"] = {
            ["en"] = "Position",
            ["zh-cn"] = "坐标位置",
            ["ja"] = "座標",
            ["ko"] = "좌표",
            ["fr"] = "Position",
            ["de"] = "Position",
            ["es"] = "Posición",
            ["ru"] = "Позиция",
        },
        ["toggle_quality"] = {
            ["en"] = "Quality",
            ["zh-cn"] = "画质等级",
            ["ja"] = "画質",
            ["ko"] = "화질",
            ["fr"] = "Qualité",
            ["de"] = "Qualität",
            ["es"] = "Calidad",
            ["ru"] = "Качество",
        },
        ["toggle_reset_done"] = {
            ["en"] = "Position reset to top center.",
            ["zh-cn"] = "重置完成",
            ["ja"] = "位置をリセットしました",
            ["ko"] = "위치가 초기화되었습니다",
            ["fr"] = "Position réinitialisée",
            ["de"] = "Position zurückgesetzt",
            ["es"] = "Posición restablecida",
            ["ru"] = "Позиция сброшена",
        },
        ["toggle_reset_position"] = {
            ["en"] = "Reset position",
            ["zh-cn"] = "重置位置",
            ["ja"] = "位置リセット",
            ["ko"] = "위치 초기화",
            ["fr"] = "Réinitialiser la position",
            ["de"] = "Position zurücksetzen",
            ["es"] = "Restablecer posición",
            ["ru"] = "Сбросить позицию",
        },
        ["toggle_resolution"] = {
            ["en"] = "Resolution",
            ["zh-cn"] = "屏幕尺寸",
            ["ja"] = "解像度",
            ["ko"] = "해상도",
            ["fr"] = "Résolution",
            ["de"] = "Auflösung",
            ["es"] = "Resolución",
            ["ru"] = "Разрешение",
        },
        ["toggle_server_time"] = {
            ["en"] = "Server Time",
            ["zh-cn"] = "开服时长",
            ["ja"] = "サーバー時間",
            ["ko"] = "서버 시간",
            ["fr"] = "Temps serveur",
            ["de"] = "Serverzeit",
            ["es"] = "Tiempo del servidor",
            ["ru"] = "Время сервера",
        },
        ["toggle_team"] = {
            ["en"] = "Team",
            ["zh-cn"] = "队伍名称",
            ["ja"] = "チーム",
            ["ko"] = "팀",
            ["fr"] = "Équipe",
            ["de"] = "Team",
            ["es"] = "Equipo",
            ["ru"] = "Команда",
        },
        ["toggle_template"] = {
            ["en"] = "Display template",
            ["zh-cn"] = "显示模板",
            ["ja"] = "表示テンプレート",
            ["ko"] = "표시 템플릿",
            ["fr"] = "Modèle d'affichage",
            ["de"] = "Anzeigevorlage",
            ["es"] = "Plantilla de visualización",
            ["ru"] = "Шаблон отображения",
        },
        ["toggle_template_hint"] = {
            ["en"] = "Template tokens: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["zh-cn"] = "模板占位符：{time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["ja"] = "テンプレート: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["ko"] = "템플릿: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["fr"] = "Modèle : {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["de"] = "Vorlage: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["es"] = "Plantilla: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["ru"] = "Шаблон: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
        },
        ["toggle_time"] = {
            ["en"] = "Local time",
            ["zh-cn"] = "本地时间",
            ["ja"] = "現地時間",
            ["ko"] = "현지 시간",
            ["fr"] = "Heure locale",
            ["de"] = "Ortszeit",
            ["es"] = "Hora local",
            ["ru"] = "Местное время",
        },
        ["toggle_uptime"] = {
            ["en"] = "Runtime",
            ["zh-cn"] = "运行时间",
            ["ja"] = "稼働時間",
            ["ko"] = "실행 시간",
            ["fr"] = "Durée d'exécution",
            ["de"] = "Laufzeit",
            ["es"] = "Tiempo activo",
            ["ru"] = "Время работы",
        },
        ["toggle_user_id"] = {
            ["en"] = "User ID",
            ["zh-cn"] = "用户编号",
            ["ja"] = "ユーザーID",
            ["ko"] = "사용자 ID",
            ["fr"] = "ID utilisateur",
            ["de"] = "Benutzer-ID",
            ["es"] = "ID de usuario",
            ["ru"] = "ID игрока",
        },
        ["toggle_username"] = {
            ["en"] = "Username",
            ["zh-cn"] = "玩家账号",
            ["ja"] = "ユーザー名",
            ["ko"] = "사용자 이름",
            ["fr"] = "Nom d'utilisateur",
            ["de"] = "Benutzername",
            ["es"] = "Usuario",
            ["ru"] = "Имя игрока",
        },
        ["ui_parent"] = {
            ["en"] = "UI parent",
            ["zh-cn"] = "界面父级",
            ["ja"] = "UIの親",
            ["ko"] = "UI 부모",
            ["fr"] = "Parent UI",
            ["de"] = "UI-Elternteil",
            ["es"] = "Padre de UI",
            ["ru"] = "Родитель UI",
        },
        ["use_stroke"] = {
            ["en"] = "Show outlines",
            ["zh-cn"] = "显示描边",
            ["ja"] = "枠線",
            ["ko"] = "테두리",
            ["fr"] = "Bordures",
            ["de"] = "Rahmen",
            ["es"] = "Bordes",
            ["ru"] = "Обводка",
        },
        ["utilities"] = {
            ["en"] = "Utilities",
            ["zh-cn"] = "工具示例",
            ["ja"] = "ツール",
            ["ko"] = "도구",
            ["fr"] = "Outils",
            ["de"] = "Werkzeuge",
            ["es"] = "Herramientas",
            ["ru"] = "Инструменты",
        },
        ["window_height"] = {
            ["en"] = "Window height",
            ["zh-cn"] = "窗口高度",
            ["ja"] = "ウィンドウ高さ",
            ["ko"] = "창 높이",
            ["fr"] = "Hauteur",
            ["de"] = "Fensterhöhe",
            ["es"] = "Alto de ventana",
            ["ru"] = "Высота окна",
        },
        ["window_padding"] = {
            ["en"] = "Inner padding",
            ["zh-cn"] = "窗口边距",
            ["ja"] = "余白",
            ["ko"] = "안쪽 여백",
            ["fr"] = "Marge interne",
            ["de"] = "Innenabstand",
            ["es"] = "Margen interior",
            ["ru"] = "Внутренний отступ",
        },
        ["window_width"] = {
            ["en"] = "Window width",
            ["zh-cn"] = "窗口宽度",
            ["ja"] = "ウィンドウ幅",
            ["ko"] = "창 너비",
            ["fr"] = "Largeur",
            ["de"] = "Fensterbreite",
            ["es"] = "Ancho de ventana",
            ["ru"] = "Ширина окна",
        },
    }
    local errors = {
        ["MiniBlock-E1001"] = {
            ["en"] = "Required executor API is unavailable.",
            ["zh-cn"] = "缺少接口",
            ["ja"] = "Required executor API is unavailable.",
            ["ko"] = "Required executor API is unavailable.",
            ["fr"] = "Required executor API is unavailable.",
            ["de"] = "Required executor API is unavailable.",
            ["es"] = "Required executor API is unavailable.",
            ["ru"] = "Required executor API is unavailable.",
        },
        ["MiniBlock-E1002"] = {
            ["en"] = "Module source is empty or missing.",
            ["zh-cn"] = "模块缺失",
            ["ja"] = "Module source is empty or missing.",
            ["ko"] = "Module source is empty or missing.",
            ["fr"] = "Module source is empty or missing.",
            ["de"] = "Module source is empty or missing.",
            ["es"] = "Module source is empty or missing.",
            ["ru"] = "Module source is empty or missing.",
        },
        ["MiniBlock-E1003"] = {
            ["en"] = "Module compilation failed.",
            ["zh-cn"] = "编译失败",
            ["ja"] = "Module compilation failed.",
            ["ko"] = "Module compilation failed.",
            ["fr"] = "Module compilation failed.",
            ["de"] = "Module compilation failed.",
            ["es"] = "Module compilation failed.",
            ["ru"] = "Module compilation failed.",
        },
        ["MiniBlock-E1004"] = {
            ["en"] = "Module initialization failed.",
            ["zh-cn"] = "初始失败",
            ["ja"] = "Module initialization failed.",
            ["ko"] = "Module initialization failed.",
            ["fr"] = "Module initialization failed.",
            ["de"] = "Module initialization failed.",
            ["es"] = "Module initialization failed.",
            ["ru"] = "Module initialization failed.",
        },
        ["MiniBlock-E1005"] = {
            ["en"] = "Module must return an initialization function.",
            ["zh-cn"] = "模块无效",
            ["ja"] = "Module must return an initialization function.",
            ["ko"] = "Module must return an initialization function.",
            ["fr"] = "Module must return an initialization function.",
            ["de"] = "Module must return an initialization function.",
            ["es"] = "Module must return an initialization function.",
            ["ru"] = "Module must return an initialization function.",
        },
        ["MiniBlock-E1006"] = {
            ["en"] = "Required MiniBlock API is missing.",
            ["zh-cn"] = "接口缺失",
            ["ja"] = "Required MiniBlock API is missing.",
            ["ko"] = "Required MiniBlock API is missing.",
            ["fr"] = "Required MiniBlock API is missing.",
            ["de"] = "Required MiniBlock API is missing.",
            ["es"] = "Required MiniBlock API is missing.",
            ["ru"] = "Required MiniBlock API is missing.",
        },
        ["MiniBlock-E1007"] = {
            ["en"] = "UI initialization failed.",
            ["zh-cn"] = "界面错误",
            ["ja"] = "UI initialization failed.",
            ["ko"] = "UI initialization failed.",
            ["fr"] = "UI initialization failed.",
            ["de"] = "UI initialization failed.",
            ["es"] = "UI initialization failed.",
            ["ru"] = "UI initialization failed.",
        },
        ["MiniBlock-E1008"] = {
            ["en"] = "Singleton registration failed.",
            ["zh-cn"] = "注册失败",
            ["ja"] = "Singleton registration failed.",
            ["ko"] = "Singleton registration failed.",
            ["fr"] = "Singleton registration failed.",
            ["de"] = "Singleton registration failed.",
            ["es"] = "Singleton registration failed.",
            ["ru"] = "Singleton registration failed.",
        },
        ["MiniBlock-E2001"] = {
            ["en"] = "UI property assignment failed.",
            ["zh-cn"] = "属性失败",
            ["ja"] = "UI property assignment failed.",
            ["ko"] = "UI property assignment failed.",
            ["fr"] = "UI property assignment failed.",
            ["de"] = "UI property assignment failed.",
            ["es"] = "UI property assignment failed.",
            ["ru"] = "UI property assignment failed.",
        },
        ["MiniBlock-E2002"] = {
            ["en"] = "Callback execution failed.",
            ["zh-cn"] = "回调失败",
            ["ja"] = "Callback execution failed.",
            ["ko"] = "Callback execution failed.",
            ["fr"] = "Callback execution failed.",
            ["de"] = "Callback execution failed.",
            ["es"] = "Callback execution failed.",
            ["ru"] = "Callback execution failed.",
        },
        ["MiniBlock-E2003"] = {
            ["en"] = "Event connection failed.",
            ["zh-cn"] = "连接失败",
            ["ja"] = "Event connection failed.",
            ["ko"] = "Event connection failed.",
            ["fr"] = "Event connection failed.",
            ["de"] = "Event connection failed.",
            ["es"] = "Event connection failed.",
            ["ru"] = "Event connection failed.",
        },
        ["MiniBlock-E2004"] = {
            ["en"] = "Scheduled task failed.",
            ["zh-cn"] = "任务失败",
            ["ja"] = "Scheduled task failed.",
            ["ko"] = "Scheduled task failed.",
            ["fr"] = "Scheduled task failed.",
            ["de"] = "Scheduled task failed.",
            ["es"] = "Scheduled task failed.",
            ["ru"] = "Scheduled task failed.",
        },
        ["MiniBlock-E3001"] = {
            ["en"] = "Settings file is invalid or incompatible.",
            ["zh-cn"] = "设置无效",
            ["ja"] = "Settings file is invalid or incompatible.",
            ["ko"] = "Settings file is invalid or incompatible.",
            ["fr"] = "Settings file is invalid or incompatible.",
            ["de"] = "Settings file is invalid or incompatible.",
            ["es"] = "Settings file is invalid or incompatible.",
            ["ru"] = "Settings file is invalid or incompatible.",
        },
        ["MiniBlock-E3002"] = {
            ["en"] = "Settings encoding failed.",
            ["zh-cn"] = "编码失败",
            ["ja"] = "Settings encoding failed.",
            ["ko"] = "Settings encoding failed.",
            ["fr"] = "Settings encoding failed.",
            ["de"] = "Settings encoding failed.",
            ["es"] = "Settings encoding failed.",
            ["ru"] = "Settings encoding failed.",
        },
        ["MiniBlock-E3003"] = {
            ["en"] = "Settings could not be saved.",
            ["zh-cn"] = "保存失败",
            ["ja"] = "Settings could not be saved.",
            ["ko"] = "Settings could not be saved.",
            ["fr"] = "Settings could not be saved.",
            ["de"] = "Settings could not be saved.",
            ["es"] = "Settings could not be saved.",
            ["ru"] = "Settings could not be saved.",
        },
        ["MiniBlock-E3004"] = {
            ["en"] = "Unknown theme.",
            ["zh-cn"] = "主题无效",
            ["ja"] = "Unknown theme.",
            ["ko"] = "Unknown theme.",
            ["fr"] = "Unknown theme.",
            ["de"] = "Unknown theme.",
            ["es"] = "Unknown theme.",
            ["ru"] = "Unknown theme.",
        },
        ["MiniBlock-E3005"] = {
            ["en"] = "Invalid configuration value.",
            ["zh-cn"] = "参数无效",
            ["ja"] = "Invalid configuration value.",
            ["ko"] = "Invalid configuration value.",
            ["fr"] = "Invalid configuration value.",
            ["de"] = "Invalid configuration value.",
            ["es"] = "Invalid configuration value.",
            ["ru"] = "Invalid configuration value.",
        },
        ["MiniBlock-E9001"] = {
            ["en"] = "Diagnostic test error.",
            ["zh-cn"] = "诊断错误",
            ["ja"] = "Diagnostic test error.",
            ["ko"] = "Diagnostic test error.",
            ["fr"] = "Diagnostic test error.",
            ["de"] = "Diagnostic test error.",
            ["es"] = "Diagnostic test error.",
            ["ru"] = "Diagnostic test error.",
        },
        ["MiniBlock-E9999"] = {
            ["en"] = "An unexpected error occurred.",
            ["zh-cn"] = "未知错误",
            ["ja"] = "An unexpected error occurred.",
            ["ko"] = "An unexpected error occurred.",
            ["fr"] = "An unexpected error occurred.",
            ["de"] = "An unexpected error occurred.",
            ["es"] = "An unexpected error occurred.",
            ["ru"] = "An unexpected error occurred.",
        },
    }
    local languageOrder = { "en", "zh-cn", "ja", "ko", "fr", "de", "es", "ru" }
    local languageInfo = {
        en = { label = "English", flag = "🇬🇧" },
        ["zh-cn"] = { label = "简体中文", flag = "🇨🇳" },
        ja = { label = "日本語", flag = "🇯🇵" },
        ko = { label = "한국어", flag = "🇰🇷" },
        fr = { label = "Français", flag = "🇫🇷" },
        de = { label = "Deutsch", flag = "🇩🇪" },
        es = { label = "Español", flag = "🇪🇸" },
        ru = { label = "Русский", flag = "🇷🇺" },
    }
    MiniBlock.Languages = languageInfo
    MiniBlock.LanguageOrder = languageOrder

    MiniBlock.Messages, MiniBlock.ErrorMessages = catalog, errors
    MiniBlock.errors = MiniBlock.errors or {}
    MiniBlock._localizedObjects = setmetatable({}, { __mode = "k" })
    local lastCopies = {}
    local function language()
        local code = tostring(MiniBlock.Config and MiniBlock.Config.Language or "en"):lower()
        return languageInfo[code] and code or "en"
    end

    local function localeCode(locale)
        local value = tostring(locale or ""):lower():gsub("_", "-")
        if value:match("^zh") or value:find("chinese", 1, true) then
            return "zh-cn"
        end
        for code in pairs(languageInfo) do
            if code ~= "en" and (value == code or value:match("^" .. code .. "%-")) then
                return code
            end
        end
        return "en"
    end
    function MiniBlock:T(key)
        local item = catalog[key] or errors[key]
        return item and (item[language()] or item.en) or tostring(key)
    end
    local function localizedValue(self, object, property, key, icon)
        local value = self:IconText(icon, self:T(key))
        if
            property == "Text"
            and object.RichText ~= nil
            and self.Utilities
            and self.Utilities.RichText
        then
            object.RichText = true
            value = self.Utilities.RichText(value)
        end
        return value
    end

    function MiniBlock:BindText(object, key, property, icon)
        if not object then
            return
        end
        property = property or "Text"
        self._localizedObjects[object] = self._localizedObjects[object] or {}
        self._localizedObjects[object][property] = { key = key, icon = icon }
        object[property] = localizedValue(self, object, property, key, icon)
    end
    function MiniBlock:_RefreshLanguage()
        for object, bindings in pairs(self._localizedObjects) do
            if object.Parent then
                for property, binding in pairs(bindings) do
                    if type(binding) == "table" then
                        object[property] =
                            localizedValue(self, object, property, binding.key, binding.icon)
                    else
                        object[property] = self:T(binding)
                    end
                end
            else
                self._localizedObjects[object] = nil
            end
        end
    end
    function MiniBlock:DetectLanguage()
        local locales = {}
        local okService, service = pcall(game.GetService, game, "LocalizationService")
        if okService and service then
            pcall(function()
                locales[#locales + 1] = service.SystemLocaleId
            end)
            pcall(function()
                locales[#locales + 1] = service.RobloxLocaleId
            end)
        end
        local okPlayers, players = pcall(game.GetService, game, "Players")
        if okPlayers and players and players.LocalPlayer then
            pcall(function()
                locales[#locales + 1] = players.LocalPlayer.LocaleId
            end)
        end
        for _, locale in ipairs(locales) do
            local code = localeCode(locale)
            if code ~= "en" then
                return code
            end
        end
        return "en"
    end

    function MiniBlock:SetLanguage(value, persist)
        value = tostring(value or ""):lower():gsub("_", "-")
        local auto = value == "auto"
        if auto then
            value = self:DetectLanguage()
        elseif value == "zh" or value == "zh-hans" then
            value = "zh-cn"
        elseif value == "zh-hant" or value == "zh-hk" or value == "zh-mo" then
            value = "zh-cn"
        end
        if not languageInfo[value] then
            return false, self:T("MiniBlock-E3005")
        end
        self.Config.LanguageAuto = auto
        self.Config.Language = value
        self:_RefreshLanguage()
        if self.ApplyTheme then
            self:ApplyTheme()
        end
        if self.SetVisible and self._gui then
            self:SetVisible(self._visible)
        end
        if persist ~= false and self.SaveSettings then
            self:SaveSettings()
        end
        return true
    end
    function MiniBlock:FormatError(record)
        local code = errors[record.code] and record.code or "MiniBlock-E9999"
        return table.concat({
            "[MiniBlock][ERROR][" .. code .. "] " .. self:T(code),
            "Version: " .. tostring(self.Version or "unknown"),
            "Time: " .. tostring(record.time),
            "Context: " .. tostring(record.context),
            "Count: " .. tostring(record.count or 1),
            "Details: " .. tostring(record.detail),
            "Traceback: " .. tostring(record.trace or "unavailable"),
        }, "\n")
    end
    function MiniBlock:CopyError(record)
        record = record or self.errors[#self.errors]
        if not record then
            return false, self:T("no_errors")
        end
        local copy = type(setclipboard) == "function" and setclipboard or toclipboard
        if type(copy) ~= "function" then
            return false, self:T("clipboard_unavailable")
        end
        local ok, result = pcall(copy, self:FormatError(record))
        ok = ok and result ~= false
        return ok, self:T(ok and "copied" or "clipboard_unavailable")
    end
    function MiniBlock:GetErrors()
        local result = {}
        for i, record in ipairs(self.errors) do
            result[i] = {}
            for k, v in pairs(record) do
                result[i][k] = v
            end
            result[i].text = self:FormatError(record)
        end
        return result
    end
    function MiniBlock:ReportError(code, context, detail, options)
        if self._reporting then
            return nil
        end
        self._reporting = true
        local ok, record = pcall(function()
            return MiniBlock:_BuildErrorReport(code, context, detail, options)
        end)
        self._reporting = false
        return ok and record or nil
    end
    function MiniBlock:_BuildErrorReport(code, context, detail, options)
        options = type(options) == "table" and options or {}
        code = errors[code] and code or "MiniBlock-E9999"
        local raw = type(detail) == "table" and detail.message or detail
        local trace = type(detail) == "table" and detail.trace or nil
        local timestamp = os.date and os.date("!%Y-%m-%dT%H:%M:%SZ") or tostring(os.clock())
        local record = {
            code = code,
            context = tostring(context or "runtime"),
            detail = tostring(raw or "unavailable"),
            trace = trace,
            time = timestamp,
            count = 1,
        }
        local previous = self.errors[#self.errors]
        local now = os.clock()
        local duplicate = previous
            and previous.code == code
            and previous.context == record.context
            and previous.detail == record.detail
            and now - (previous.clock or 0) < 2
        if duplicate then
            previous.count = previous.count + 1
            record = previous
        else
            record.clock = now
            self.errors[#self.errors + 1] = record
            if #self.errors > 50 then
                table.remove(self.errors, 1)
            end
        end
        record.text = self:FormatError(record)
        if not duplicate and type(warn) == "function" then
            pcall(warn, record.text)
        end
        local signature = code .. "\0" .. record.context .. "\0" .. record.detail
        if
            (not self.Config or self.Config.AutoCopyErrors ~= false)
            and now - (lastCopies[signature] or -math.huge) >= 2
        then
            record.copied = self:CopyError(record)
            lastCopies[signature] = now
        end
        if
            not duplicate
            and options.Popup ~= false
            and self.Notify
            and self._gui
            and not self._destroying
        then
            pcall(self.Notify, self, code, self:T(code), false, { Key = code, MessageKey = code })
        end
        return record
    end
    function MiniBlock:Run(context, callback, ...)
        if type(callback) ~= "function" then
            return true
        end
        local result = table.pack(self:Capture(callback, ...))
        if not result[1] then
            self:ReportError("MiniBlock-E2002", context, result[2])
        end
        return table.unpack(result, 1, result.n)
    end
    function MiniBlock:Capture(callback, ...)
        local args = table.pack(...)
        return xpcall(function()
            return callback(table.unpack(args, 1, args.n))
        end, function(err)
            local message = tostring(err)
            return {
                message = message,
                trace = debug and type(debug.traceback) == "function" and debug.traceback(
                    message,
                    2
                ) or message,
            }
        end)
    end
end
