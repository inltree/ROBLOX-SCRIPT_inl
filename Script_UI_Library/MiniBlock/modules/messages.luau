-- Central UI translations, stable error codes and diagnostic reports.
return function(MiniBlock)
    local catalog = {
        notice = { en = "Notification", ["zh-cn"] = "系统通知" },
        close = { en = "Close", ["zh-cn"] = "关闭界面" },
        show = { en = "Show", ["zh-cn"] = "显示界面" },
        hide = { en = "Hide", ["zh-cn"] = "隐藏界面" },
        restore = { en = "Restore", ["zh-cn"] = "恢复界面" },
        settings = { en = "Settings", ["zh-cn"] = "界面设置" },
        shortcuts = { en = "Shortcuts", ["zh-cn"] = "快捷功能" },
        on = { en = "ON", ["zh-cn"] = "开启状态" },
        off = { en = "OFF", ["zh-cn"] = "关闭状态" },
        enabled_features = { en = "Enabled features", ["zh-cn"] = "启用功能" },
        features = { en = "Features", ["zh-cn"] = "快捷功能" },
        sample_feature = { en = "Sample feature", ["zh-cn"] = "示例功能" },
        strength = { en = "Strength", ["zh-cn"] = "功能强度" },
        note = { en = "Note", ["zh-cn"] = "备注说明" },
        input_hint = { en = "Type and press Enter", ["zh-cn"] = "输入回车" },
        test_notice = { en = "Test notification", ["zh-cn"] = "测试通知" },
        ready = {
            en = "Hold a toggle to pin a shortcut. Tap Settings for details.",
            ["zh-cn"] = "长按收藏 · 点开设置",
        },
        theme = { en = "Theme", ["zh-cn"] = "主题样式" },
        language = { en = "Language", ["zh-cn"] = "界面语言" },
        hud = { en = "Feature status panel", ["zh-cn"] = "功能面板" },
        hud_position = { en = "Status panel position", ["zh-cn"] = "面板位置" },
        display = { en = "Display", ["zh-cn"] = "屏幕适配" },
        scale = { en = "UI scale", ["zh-cn"] = "界面缩放" },
        window_width = { en = "Window width", ["zh-cn"] = "窗口宽度" },
        window_height = { en = "Window height", ["zh-cn"] = "窗口高度" },
        popup_position = { en = "Popup position", ["zh-cn"] = "弹窗位置" },
        popup_size = { en = "Popup size and duration", ["zh-cn"] = "弹窗尺寸" },
        popup_width = { en = "Popup width", ["zh-cn"] = "弹窗宽度" },
        popup_height = { en = "Popup height", ["zh-cn"] = "弹窗高度" },
        popup_duration = { en = "Duration (seconds)", ["zh-cn"] = "显示时长" },
        auto_copy = { en = "Auto-copy errors", ["zh-cn"] = "自动复制" },
        copy_error = { en = "Copy last error", ["zh-cn"] = "复制错误" },
        no_errors = { en = "No errors recorded.", ["zh-cn"] = "暂无错误" },
        copied = { en = "Error report copied.", ["zh-cn"] = "复制成功" },
        clipboard_unavailable = {
            en = "Clipboard API unavailable. The report remains in GetErrors().",
            ["zh-cn"] = "剪贴板不可用，报告仍在 GetErrors()。",
        },
        save = { en = "Save settings", ["zh-cn"] = "保存设置" },
        saved = { en = "Settings saved.", ["zh-cn"] = "保存成功" },
        invalid_layout = {
            en = "Invalid notification layout.",
            ["zh-cn"] = "布局无效",
        },
        shortcut_hint = {
            en = "Tap to switch · Hold to remove",
            ["zh-cn"] = "轻点切换 · 长按移除",
        },
        style_preset = { en = "Style preset", ["zh-cn"] = "外观预设" },
        appearance = { en = "Appearance", ["zh-cn"] = "外观设置" },
        corner_radius = { en = "Window radius", ["zh-cn"] = "窗口圆角" },
        control_radius = { en = "Control radius", ["zh-cn"] = "按钮圆角" },
        row_height = { en = "Row height", ["zh-cn"] = "按钮高度" },
        item_spacing = { en = "Button gap", ["zh-cn"] = "按钮间距" },
        window_padding = { en = "Inner padding", ["zh-cn"] = "窗口边距" },
        text_size = { en = "Text size", ["zh-cn"] = "文字大小" },
        header_height = { en = "Header height", ["zh-cn"] = "标题高度" },
        opacity = { en = "Transparency", ["zh-cn"] = "透明程度" },
        use_stroke = { en = "Show outlines", ["zh-cn"] = "显示描边" },
        stroke_width = { en = "Outline width", ["zh-cn"] = "描边粗细" },
        reduced_motion = { en = "Reduce motion", ["zh-cn"] = "减少动画" },
        shortcut_layout = { en = "Shortcut layout", ["zh-cn"] = "快捷排版" },
        shortcut_columns = { en = "Maximum columns", ["zh-cn"] = "最多列数" },
        shortcut_width = { en = "Panel width", ["zh-cn"] = "面板宽度" },
        shortcut_height = { en = "Maximum height", ["zh-cn"] = "面板高度" },
        shortcut_fold = { en = "Fold shortcuts", ["zh-cn"] = "折叠面板" },
        second_feature = { en = "Another feature", ["zh-cn"] = "第二功能" },
        utilities = { en = "Utilities", ["zh-cn"] = "工具示例" },
        toggle_panel = { en = "Top status bar", ["zh-cn"] = "顶部状态" },
        toggle_time = { en = "Local time", ["zh-cn"] = "本地时间" },
        toggle_uptime = { en = "Runtime", ["zh-cn"] = "运行时间" },
        toggle_errors = { en = "Errors", ["zh-cn"] = "错误数量" },
        toggle_job = { en = "Job ID", ["zh-cn"] = "工作编号" },
        toggle_place = { en = "Place ID", ["zh-cn"] = "地图编号" },
        toggle_players = { en = "Players", ["zh-cn"] = "玩家数量" },
        toggle_template = { en = "Display template", ["zh-cn"] = "显示模板" },
        toggle_template_hint = {
            en = "Template tokens: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["zh-cn"] = "模板占位符：{time} {uptime} {errors} {job} {place} {players} {version} {extra}",
        },
        toggle_extra = { en = "Custom text", ["zh-cn"] = "附加文本" },
        toggle_reset_position = { en = "Reset position", ["zh-cn"] = "重置位置" },
        toggle_clear_errors = { en = "Clear error count", ["zh-cn"] = "清零报错" },
        toggle_options = { en = "Status bar settings", ["zh-cn"] = "状态设置" },
        toggle_hint = {
            en = "Tap the right side for status settings.",
            ["zh-cn"] = "右侧打开设置",
        },
        toggle_reset_done = {
            en = "Position reset to top center.",
            ["zh-cn"] = "重置完成",
        },
        ui_parent = { en = "UI parent", ["zh-cn"] = "界面父级" },
        capsule_settings = { en = "MiniBlock settings", ["zh-cn"] = "胶囊设置" },
        toggle_player = { en = "Player", ["zh-cn"] = "玩家名称" },
        toggle_ping = { en = "Ping", ["zh-cn"] = "网络延迟" },
        toggle_health = { en = "Health", ["zh-cn"] = "生命状态" },
        toggle_position = { en = "Position", ["zh-cn"] = "坐标位置" },
        toggle_account = { en = "Account age", ["zh-cn"] = "账号年龄" },
        toggle_user_id = { en = "User ID", ["zh-cn"] = "用户编号" },
        toggle_member = { en = "Membership", ["zh-cn"] = "会员状态" },
        toggle_map_name = { en = "Map name", ["zh-cn"] = "地图名称" },
        toggle_max_players = { en = "Max players", ["zh-cn"] = "最大玩家" },
        toggle_joined = { en = "Joined", ["zh-cn"] = "累计加入" },
        toggle_left = { en = "Left", ["zh-cn"] = "累计退出" },
        toggle_friends = { en = "Server contacts", ["zh-cn"] = "同服好友" },
        toggle_fps = { en = "FPS", ["zh-cn"] = "帧率数值" },
        toggle_memory = { en = "Memory", ["zh-cn"] = "内存占用" },
        toggle_username = { en = "Username", ["zh-cn"] = "玩家账号" },
        toggle_team = { en = "Team", ["zh-cn"] = "队伍名称" },
        toggle_creator = { en = "Creator", ["zh-cn"] = "地图作者" },
        toggle_genre = { en = "Genre", ["zh-cn"] = "地图类型" },
        toggle_place_version = { en = "Place Version", ["zh-cn"] = "地图版本" },
        toggle_game_id = { en = "Game Id", ["zh-cn"] = "游戏编号" },
        toggle_server_time = { en = "Server Time", ["zh-cn"] = "开服时长" },
        toggle_platform = { en = "Platform", ["zh-cn"] = "运行平台" },
        toggle_executor = { en = "Executor", ["zh-cn"] = "执行器名" },
        toggle_device = { en = "Device", ["zh-cn"] = "设备类型" },
        toggle_input = { en = "Input", ["zh-cn"] = "输入方式" },
        toggle_resolution = { en = "Resolution", ["zh-cn"] = "屏幕尺寸" },
        toggle_quality = { en = "Quality", ["zh-cn"] = "画质等级" },
        toggle_locale = { en = "Locale", ["zh-cn"] = "系统语言" },
        capsule_text_color = { en = "Text color", ["zh-cn"] = "文本颜色" },
        capsule_value_color = { en = "Value color", ["zh-cn"] = "数值颜色" },
        selected_count = { en = "Selected", ["zh-cn"] = "已选数量" },
        multi_dropdown = { en = "Multi dropdown", ["zh-cn"] = "多选下拉" },
        enable_all = { en = "Enable all fields", ["zh-cn"] = "一键全开" },
        open_console = { en = "Open console", ["zh-cn"] = "打开控制台" },
        console_opened = { en = "Console opened", ["zh-cn"] = "控制台已开" },
        console_unavailable = { en = "Console unavailable", ["zh-cn"] = "控制台不可" },
        all_enabled = { en = "All capsule fields enabled", ["zh-cn"] = "状态全开" },
        appearance_settings = { en = "Appearance", ["zh-cn"] = "外观设置" },
        status_fields = { en = "Status fields", ["zh-cn"] = "状态字段" },
        action_settings = { en = "Actions", ["zh-cn"] = "操作管理" },
        status_basic = { en = "Basic fields", ["zh-cn"] = "基础显示" },
        status_player = { en = "Player fields", ["zh-cn"] = "玩家信息" },
        status_map = { en = "Map & server", ["zh-cn"] = "地图服务" },
        status_system = { en = "System fields", ["zh-cn"] = "系统信息" },
        copy = { en = "Copy", ["zh-cn"] = "复制" },
        load_settings = { en = "Load settings", ["zh-cn"] = "加载设置" },
        reset_settings = { en = "Reset defaults", ["zh-cn"] = "恢复默认" },
        defaults_preview = { en = "Defaults applied", ["zh-cn"] = "默认已用" },
        settings_loaded = { en = "Settings loaded", ["zh-cn"] = "设置载入" },
        copy_player_info = { en = "Copy player info", ["zh-cn"] = "复制资料" },
        player_info_copied = { en = "Player info copied.", ["zh-cn"] = "复制成功" },
        confirm_title = { en = "Confirm action", ["zh-cn"] = "确认操作" },
        confirm_message = {
            en = "This action cannot be undone.",
            ["zh-cn"] = "此操作不可撤销。",
        },
        confirm_action = { en = "Confirm", ["zh-cn"] = "确认执行" },
        cancel = { en = "Cancel", ["zh-cn"] = "取消操作" },
        danger_action = { en = "Danger action", ["zh-cn"] = "危险操作" },
        confirm_done = { en = "Confirmed.", ["zh-cn"] = "确认完成" },
        label_preview = { en = "Label preview", ["zh-cn"] = "标签预览" },
        section_basic = { en = "### Basics", ["zh-cn"] = "### 基础控件" },
        section_choice = { en = "### Choices", ["zh-cn"] = "### 选择控件" },
        section_advanced = { en = "### Advanced", ["zh-cn"] = "### 高级组件" },
        section_appearance = { en = "### Appearance", ["zh-cn"] = "### 外观设置" },
        section_behavior = { en = "### Behavior", ["zh-cn"] = "### 行为设置" },
        section_shortcuts = { en = "### Shortcuts & config", ["zh-cn"] = "### 快捷配置" },
        section_interaction = { en = "### Interaction", ["zh-cn"] = "### 交互弹窗" },
        section_notifications = { en = "### Notifications", ["zh-cn"] = "### 通知演示" },
        section_danger = { en = "### Danger zone", ["zh-cn"] = "### 危险操作" },
        button_sample = { en = "Sample button", ["zh-cn"] = "示例按钮" },
        rich_text_demo = {
            en = "**Bold** · ~~Strike~~ · [color=#FF5555]Color[/color]",
            ["zh-cn"] = "**粗体** · ~~删除线~~ · [color=#FF5555]彩色[/color]",
        },
        divider_preview = { en = "Divider", ["zh-cn"] = "分隔线条" },
        keybind_sample = { en = "Keybind", ["zh-cn"] = "按键绑定" },
        confirm_dialog = { en = "Confirm dialog", ["zh-cn"] = "确认弹窗" },
        custom_dialog = { en = "Custom dialog", ["zh-cn"] = "高级弹窗" },
        second_panel = { en = "Additional panel", ["zh-cn"] = "附加面板" },
        destroy_panel = { en = "Destroy panel", ["zh-cn"] = "销毁面板" },
        notification_center = { en = "Center", ["zh-cn"] = "居中显示" },
        notification_top_center = { en = "Top center", ["zh-cn"] = "上方居中" },
        notification_bottom_center = { en = "Bottom center", ["zh-cn"] = "下方居中" },
        notification_custom = { en = "Custom position", ["zh-cn"] = "自由位置" },
    }
    local errors = {
        ["MiniBlock-E1001"] = {
            en = "Required executor API is unavailable.",
            ["zh-cn"] = "缺少接口",
        },
        ["MiniBlock-E1002"] = {
            en = "Module source is empty or missing.",
            ["zh-cn"] = "模块缺失",
        },
        ["MiniBlock-E1003"] = {
            en = "Module compilation failed.",
            ["zh-cn"] = "编译失败",
        },
        ["MiniBlock-E1004"] = {
            en = "Module initialization failed.",
            ["zh-cn"] = "初始失败",
        },
        ["MiniBlock-E1005"] = {
            en = "Module must return an initialization function.",
            ["zh-cn"] = "模块无效",
        },
        ["MiniBlock-E1006"] = {
            en = "Required MiniBlock API is missing.",
            ["zh-cn"] = "接口缺失",
        },
        ["MiniBlock-E1007"] = {
            en = "UI initialization failed.",
            ["zh-cn"] = "界面错误",
        },
        ["MiniBlock-E1008"] = {
            en = "Singleton registration failed.",
            ["zh-cn"] = "注册失败",
        },
        ["MiniBlock-E2001"] = {
            en = "UI property assignment failed.",
            ["zh-cn"] = "属性失败",
        },
        ["MiniBlock-E2002"] = {
            en = "Callback execution failed.",
            ["zh-cn"] = "回调失败",
        },
        ["MiniBlock-E2003"] = {
            en = "Event connection failed.",
            ["zh-cn"] = "连接失败",
        },
        ["MiniBlock-E2004"] = {
            en = "Scheduled task failed.",
            ["zh-cn"] = "任务失败",
        },
        ["MiniBlock-E3001"] = {
            en = "Settings file is invalid or incompatible.",
            ["zh-cn"] = "设置无效",
        },
        ["MiniBlock-E3002"] = {
            en = "Settings encoding failed.",
            ["zh-cn"] = "编码失败",
        },
        ["MiniBlock-E3003"] = {
            en = "Settings could not be saved.",
            ["zh-cn"] = "保存失败",
        },
        ["MiniBlock-E3004"] = { en = "Unknown theme.", ["zh-cn"] = "主题无效" },
        ["MiniBlock-E3005"] = {
            en = "Invalid configuration value.",
            ["zh-cn"] = "参数无效",
        },
        ["MiniBlock-E9001"] = { en = "Diagnostic test error.", ["zh-cn"] = "诊断错误" },
        ["MiniBlock-E9999"] = {
            en = "An unexpected error occurred.",
            ["zh-cn"] = "未知错误",
        },
    }

    local languageOrder = { "en", "zh-cn", "ja", "ko", "fr", "de", "es", "ru" }
    local languageInfo = {
        en = { label = "English", flag = "🇬🇧" },
        ["zh-cn"] = { label = "简体中文", flag = "🇨🇳" },
    }
    for code, entries in pairs(extra) do
        for key, value in pairs(entries) do
            if catalog[key] then
                catalog[key][code] = value
            end
        end
    end
    local more = {
        ["ja"] = {
            all_enabled = "全項目を有効化",
            auto_copy = "エラーを自動コピー",
            button_sample = "サンプルボタン",
            capsule_text_color = "テキスト色",
            capsule_value_color = "数値色",
            clipboard_unavailable = "クリップボードが使えません。GetErrors() に残ります。",
            confirm_dialog = "確認ダイアログ",
            copy_error = "最後のエラーをコピー",
            custom_dialog = "カスタムダイアログ",
            destroy_panel = "パネルを破棄",
            divider_preview = "区切り線",
            enable_all = "全項目を有効化",
            enabled_features = "有効な機能",
            hud_position = "パネル位置",
            invalid_layout = "無効なレイアウト",
            keybind_sample = "キー割り当て",
            multi_dropdown = "複数選択",
            popup_duration = "表示時間（秒）",
            popup_height = "ポップアップ高さ",
            popup_position = "ポップアップ位置",
            popup_size = "ポップアップのサイズと時間",
            popup_width = "ポップアップ幅",
            rich_text_demo = "**太字** · ~~取消線~~ · [color=#FF5555]色[/color]",
            second_feature = "別の機能",
            second_panel = "追加パネル",
            section_advanced = "### 詳細",
            section_appearance = "### 外観",
            section_basic = "### 基本",
            section_behavior = "### 動作",
            section_choice = "### 選択",
            section_danger = "### 危険",
            section_interaction = "### 操作",
            section_notifications = "### 通知",
            section_shortcuts = "### ショートカット",
            strength = "強さ",
            toggle_hint = "右側で状態設定",
            toggle_job = "ジョブID",
            toggle_place = "プレイスID",
            toggle_players = "プレイヤー数",
            toggle_reset_done = "位置をリセットしました",
            toggle_template_hint = "テンプレート: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ui_parent = "UIの親",
            utilities = "ツール",
        },
        ["ko"] = {
            all_enabled = "모든 항목 활성화",
            auto_copy = "오류 자동 복사",
            button_sample = "예시 버튼",
            capsule_text_color = "텍스트 색상",
            capsule_value_color = "값 색상",
            clipboard_unavailable = "클립보드를 사용할 수 없습니다. GetErrors()에 남아 있습니다.",
            confirm_dialog = "확인 대화상자",
            copy_error = "마지막 오류 복사",
            custom_dialog = "사용자 대화상자",
            destroy_panel = "패널 제거",
            divider_preview = "구분선",
            enable_all = "모든 항목 활성화",
            enabled_features = "활성화된 기능",
            hud_position = "패널 위치",
            invalid_layout = "잘못된 레이아웃",
            keybind_sample = "키 바인딩",
            multi_dropdown = "다중 선택",
            popup_duration = "표시 시간(초)",
            popup_height = "팝업 높이",
            popup_position = "팝업 위치",
            popup_size = "팝업 크기 및 시간",
            popup_width = "팝업 너비",
            rich_text_demo = "**굵게** · ~~취소선~~ · [color=#FF5555]색상[/color]",
            second_feature = "다른 기능",
            second_panel = "추가 패널",
            section_advanced = "### 고급",
            section_appearance = "### 모양",
            section_basic = "### 기본",
            section_behavior = "### 동작",
            section_choice = "### 선택",
            section_danger = "### 위험",
            section_interaction = "### 상호작용",
            section_notifications = "### 알림",
            section_shortcuts = "### 단축키",
            strength = "강도",
            toggle_hint = "오른쪽에서 상태 설정",
            toggle_job = "작업 ID",
            toggle_place = "플레이스 ID",
            toggle_players = "플레이어 수",
            toggle_reset_done = "위치가 초기화되었습니다",
            toggle_template_hint = "템플릿: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ui_parent = "UI 부모",
            utilities = "도구",
        },
        ["fr"] = {
            all_enabled = "Tous les champs activés",
            auto_copy = "Copie auto des erreurs",
            button_sample = "Bouton exemple",
            capsule_text_color = "Couleur du texte",
            capsule_value_color = "Couleur des valeurs",
            clipboard_unavailable = "Presse-papiers indisponible. Le rapport reste dans GetErrors().",
            confirm_dialog = "Boîte de confirmation",
            copy_error = "Copier la dernière erreur",
            custom_dialog = "Boîte personnalisée",
            destroy_panel = "Détruire le panneau",
            divider_preview = "Séparateur",
            enable_all = "Tout activer",
            enabled_features = "Fonctions activées",
            hud_position = "Position du panneau",
            invalid_layout = "Disposition invalide",
            keybind_sample = "Raccourci clavier",
            multi_dropdown = "Sélection multiple",
            popup_duration = "Durée (secondes)",
            popup_height = "Hauteur du popup",
            popup_position = "Position du popup",
            popup_size = "Taille et durée du popup",
            popup_width = "Largeur du popup",
            rich_text_demo = "**Gras** · ~~Barré~~ · [color=#FF5555]Couleur[/color]",
            second_feature = "Autre fonction",
            second_panel = "Panneau supplémentaire",
            section_advanced = "### Avancé",
            section_appearance = "### Apparence",
            section_basic = "### Base",
            section_behavior = "### Comportement",
            section_choice = "### Choix",
            section_danger = "### Danger",
            section_interaction = "### Interaction",
            section_notifications = "### Notifications",
            section_shortcuts = "### Raccourcis",
            strength = "Intensité",
            toggle_hint = "Touchez la droite pour les réglages",
            toggle_job = "ID de session",
            toggle_place = "ID de lieu",
            toggle_players = "Joueurs",
            toggle_reset_done = "Position réinitialisée",
            toggle_template_hint = "Modèle : {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ui_parent = "Parent UI",
            utilities = "Outils",
        },
        ["de"] = {
            all_enabled = "Alle Felder aktiviert",
            auto_copy = "Fehler automatisch kopieren",
            button_sample = "Beispielbutton",
            capsule_text_color = "Textfarbe",
            capsule_value_color = "Wertfarbe",
            clipboard_unavailable = "Zwischenablage nicht verfügbar. Bericht bleibt in GetErrors().",
            confirm_dialog = "Bestätigungsdialog",
            copy_error = "Letzten Fehler kopieren",
            custom_dialog = "Eigener Dialog",
            destroy_panel = "Panel zerstören",
            divider_preview = "Trennlinie",
            enable_all = "Alle aktivieren",
            enabled_features = "Aktive Funktionen",
            hud_position = "Panelposition",
            invalid_layout = "Ungültiges Layout",
            keybind_sample = "Tastenbelegung",
            multi_dropdown = "Mehrfachauswahl",
            popup_duration = "Dauer (Sekunden)",
            popup_height = "Popup-Höhe",
            popup_position = "Popup-Position",
            popup_size = "Popup-Größe und Dauer",
            popup_width = "Popup-Breite",
            rich_text_demo = "**Fett** · ~~Durchgestrichen~~ · [color=#FF5555]Farbe[/color]",
            second_feature = "Weitere Funktion",
            second_panel = "Zusätzliches Panel",
            section_advanced = "### Erweitert",
            section_appearance = "### Aussehen",
            section_basic = "### Basis",
            section_behavior = "### Verhalten",
            section_choice = "### Auswahl",
            section_danger = "### Gefahr",
            section_interaction = "### Interaktion",
            section_notifications = "### Benachrichtigungen",
            section_shortcuts = "### Kurzaktionen",
            strength = "Stärke",
            toggle_hint = "Rechts für Statuseinstellungen",
            toggle_job = "Job-ID",
            toggle_place = "Place-ID",
            toggle_players = "Spieler",
            toggle_reset_done = "Position zurückgesetzt",
            toggle_template_hint = "Vorlage: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ui_parent = "UI-Elternteil",
            utilities = "Werkzeuge",
        },
        ["es"] = {
            all_enabled = "Todos los campos activados",
            auto_copy = "Copiar errores automáticamente",
            button_sample = "Botón de ejemplo",
            capsule_text_color = "Color del texto",
            capsule_value_color = "Color del valor",
            clipboard_unavailable = "Portapapeles no disponible. El informe queda en GetErrors().",
            confirm_dialog = "Diálogo de confirmación",
            copy_error = "Copiar último error",
            custom_dialog = "Diálogo personalizado",
            destroy_panel = "Destruir panel",
            divider_preview = "Separador",
            enable_all = "Activar todo",
            enabled_features = "Funciones activas",
            hud_position = "Posición del panel",
            invalid_layout = "Diseño no válido",
            keybind_sample = "Atajo de teclado",
            multi_dropdown = "Selección múltiple",
            popup_duration = "Duración (segundos)",
            popup_height = "Alto del popup",
            popup_position = "Posición del popup",
            popup_size = "Tamaño y duración del popup",
            popup_width = "Ancho del popup",
            rich_text_demo = "**Negrita** · ~~Tachado~~ · [color=#FF5555]Color[/color]",
            second_feature = "Otra función",
            second_panel = "Panel adicional",
            section_advanced = "### Avanzado",
            section_appearance = "### Apariencia",
            section_basic = "### Básico",
            section_behavior = "### Comportamiento",
            section_choice = "### Opciones",
            section_danger = "### Peligro",
            section_interaction = "### Interacción",
            section_notifications = "### Notificaciones",
            section_shortcuts = "### Atajos",
            strength = "Intensidad",
            toggle_hint = "Toca la derecha para ajustes",
            toggle_job = "ID de trabajo",
            toggle_place = "ID de lugar",
            toggle_players = "Jugadores",
            toggle_reset_done = "Posición restablecida",
            toggle_template_hint = "Plantilla: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ui_parent = "Padre de UI",
            utilities = "Herramientas",
        },
        ["ru"] = {
            all_enabled = "Все поля включены",
            auto_copy = "Автокопирование ошибок",
            button_sample = "Пример кнопки",
            capsule_text_color = "Цвет текста",
            capsule_value_color = "Цвет значений",
            clipboard_unavailable = "Буфер обмена недоступен. Отчёт остаётся в GetErrors().",
            confirm_dialog = "Диалог подтверждения",
            copy_error = "Копировать последнюю ошибку",
            custom_dialog = "Свой диалог",
            destroy_panel = "Уничтожить панель",
            divider_preview = "Разделитель",
            enable_all = "Включить всё",
            enabled_features = "Включённые функции",
            hud_position = "Позиция панели",
            invalid_layout = "Неверная раскладка",
            keybind_sample = "Горячая клавиша",
            multi_dropdown = "Множественный выбор",
            popup_duration = "Длительность (секунды)",
            popup_height = "Высота окна",
            popup_position = "Позиция окна",
            popup_size = "Размер и длительность окна",
            popup_width = "Ширина окна",
            rich_text_demo = "**Жирный** · ~~Зачёркнуто~~ · [color=#FF5555]Цвет[/color]",
            second_feature = "Другая функция",
            second_panel = "Доп. панель",
            section_advanced = "### Дополнительно",
            section_appearance = "### Внешний вид",
            section_basic = "### Основное",
            section_behavior = "### Поведение",
            section_choice = "### Выбор",
            section_danger = "### Опасное",
            section_interaction = "### Взаимодействие",
            section_notifications = "### Уведомления",
            section_shortcuts = "### Действия",
            strength = "Сила",
            toggle_hint = "Справа — настройки статуса",
            toggle_job = "ID задания",
            toggle_place = "ID места",
            toggle_players = "Игроки",
            toggle_reset_done = "Позиция сброшена",
            toggle_template_hint = "Шаблон: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ui_parent = "Родитель UI",
            utilities = "Инструменты",
        },
    }
    for code, entries in pairs(more) do
        for key, value in pairs(entries) do
            if catalog[key] then
                catalog[key][code] = value
            end
        end
    end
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
