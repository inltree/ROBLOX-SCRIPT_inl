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

    local languageOrder = { "en", "zh-cn", "zh-tw", "ja", "ko", "fr", "de", "es", "ru" }
    local languageInfo = {
        en = { label = "English", flag = "🇬🇧" },
        ["zh-cn"] = { label = "简体中文", flag = "🇨🇳" },
        ["zh-tw"] = { label = "繁體中文", flag = "🇹🇼" },
        ja = { label = "日本語", flag = "🇯🇵" },
        ko = { label = "한국어", flag = "🇰🇷" },
        fr = { label = "Français", flag = "🇫🇷" },
        de = { label = "Deutsch", flag = "🇩🇪" },
        es = { label = "Español", flag = "🇪🇸" },
        ru = { label = "Русский", flag = "🇷🇺" },
    }
    local extra = {
        ja = {
            notice = "通知", close = "閉じる", show = "表示", hide = "非表示",
            restore = "復元", settings = "設定", shortcuts = "ショートカット",
            on = "オン", off = "オフ", features = "機能", sample_feature = "サンプル機能",
            note = "メモ", input_hint = "入力してEnter", test_notice = "テスト通知",
            ready = "長押しで固定・設定をタップ", theme = "テーマ", language = "言語",
            hud = "ステータスパネル", display = "画面", scale = "UIスケール",
            appearance = "外観", save = "設定を保存", saved = "保存しました",
            style_preset = "スタイル", opacity = "透明度", reduced_motion = "アニメーションを減らす",
            shortcut_layout = "ショートカット配置", toggle_panel = "上部ステータス",
            toggle_time = "現地時間", toggle_uptime = "稼働時間", toggle_errors = "エラー数",
            toggle_template = "表示テンプレート", toggle_extra = "カスタムテキスト",
            toggle_reset_position = "位置リセット", toggle_clear_errors = "エラー消去",
            toggle_options = "ステータス設定", capsule_settings = "カプセル設定",
            toggle_player = "プレイヤー", toggle_ping = "通信遅延", toggle_health = "体力",
            toggle_position = "座標", toggle_account = "アカウント年齢", toggle_user_id = "ユーザーID",
            toggle_member = "メンバー", toggle_map_name = "マップ名", toggle_max_players = "最大人数",
            toggle_joined = "参加数", toggle_left = "退出数", toggle_friends = "フレンド",
            toggle_fps = "FPS", toggle_memory = "メモリ", toggle_username = "ユーザー名",
            toggle_team = "チーム", toggle_creator = "作者", toggle_genre = "ジャンル",
            toggle_place_version = "マップ版", toggle_game_id = "ゲームID",
            toggle_server_time = "サーバー時間", toggle_platform = "プラットフォーム",
            toggle_executor = "実行環境", toggle_device = "端末", toggle_input = "入力",
            toggle_resolution = "解像度", toggle_quality = "画質", toggle_locale = "地域",
            selected_count = "選択数", open_console = "コンソールを開く",
            console_opened = "コンソールを開きました", console_unavailable = "コンソール不可",
            appearance_settings = "外観設定", status_fields = "ステータス項目",
            action_settings = "操作", status_basic = "基本", status_player = "プレイヤー",
            status_map = "マップ", status_system = "システム", copy = "コピー",
            load_settings = "設定を読込", reset_settings = "既定に戻す",
            defaults_preview = "既定を適用", settings_loaded = "設定を読込済み",
            copy_player_info = "プレイヤー情報をコピー", player_info_copied = "コピーしました",
            confirm_title = "確認", confirm_message = "この操作は元に戻せません",
            confirm_action = "実行", cancel = "キャンセル", danger_action = "危険な操作",
            confirm_done = "完了", label_preview = "ラベル", notification_center = "中央",
            notification_top_center = "上中央", notification_bottom_center = "下中央",
            notification_custom = "カスタム位置", no_errors = "エラーなし", copied = "コピーしました",
            shortcut_hint = "タップで切替・長押しで削除", window_width = "ウィンドウ幅",
            window_height = "ウィンドウ高さ", text_size = "文字サイズ",
            header_height = "ヘッダー高さ", window_padding = "余白", item_spacing = "間隔",
            corner_radius = "角丸", control_radius = "ボタン角丸", row_height = "行の高さ",
            use_stroke = "枠線", stroke_width = "枠線幅", shortcut_width = "パネル幅",
            shortcut_height = "パネル高さ", shortcut_columns = "最大列", shortcut_fold = "折りたたむ",
        },
        ko = {
            notice = "알림", close = "닫기", show = "표시", hide = "숨기기",
            restore = "복원", settings = "설정", shortcuts = "단축키",
            on = "켜짐", off = "꺼짐", features = "기능", sample_feature = "예시 기능",
            note = "메모", input_hint = "입력 후 Enter", test_notice = "테스트 알림",
            ready = "길게 눌러 고정 · 설정 열기", theme = "테마", language = "언어",
            hud = "상태 패널", display = "화면", scale = "UI 크기", appearance = "모양",
            save = "설정 저장", saved = "저장됨", style_preset = "스타일",
            opacity = "투명도", reduced_motion = "애니메이션 줄이기",
            shortcut_layout = "단축키 배치", toggle_panel = "상단 상태",
            toggle_time = "현지 시간", toggle_uptime = "실행 시간", toggle_errors = "오류 수",
            toggle_template = "표시 템플릿", toggle_extra = "사용자 텍스트",
            toggle_reset_position = "위치 초기화", toggle_clear_errors = "오류 지우기",
            toggle_options = "상태 설정", capsule_settings = "캡슐 설정",
            toggle_player = "플레이어", toggle_ping = "지연 시간", toggle_health = "체력",
            toggle_position = "좌표", toggle_account = "계정 연령", toggle_user_id = "사용자 ID",
            toggle_member = "멤버십", toggle_map_name = "맵 이름", toggle_max_players = "최대 인원",
            toggle_joined = "참가 수", toggle_left = "나간 수", toggle_friends = "친구",
            toggle_fps = "FPS", toggle_memory = "메모리", toggle_username = "사용자 이름",
            toggle_team = "팀", toggle_creator = "제작자", toggle_genre = "장르",
            toggle_place_version = "맵 버전", toggle_game_id = "게임 ID",
            toggle_server_time = "서버 시간", toggle_platform = "플랫폼",
            toggle_executor = "실행기", toggle_device = "기기", toggle_input = "입력",
            toggle_resolution = "해상도", toggle_quality = "화질", toggle_locale = "지역",
            selected_count = "선택 수", open_console = "콘솔 열기",
            console_opened = "콘솔 열림", console_unavailable = "콘솔 사용 불가",
            appearance_settings = "모양 설정", status_fields = "상태 항목",
            action_settings = "작업", status_basic = "기본", status_player = "플레이어",
            status_map = "맵", status_system = "시스템", copy = "복사",
            load_settings = "설정 불러오기", reset_settings = "기본값 복원",
            defaults_preview = "기본값 적용", settings_loaded = "설정 불러옴",
            copy_player_info = "플레이어 정보 복사", player_info_copied = "복사됨",
            confirm_title = "확인", confirm_message = "이 작업은 되돌릴 수 없습니다",
            confirm_action = "실행", cancel = "취소", danger_action = "위험 작업",
            confirm_done = "완료", label_preview = "라벨", notification_center = "중앙",
            notification_top_center = "상단 중앙", notification_bottom_center = "하단 중앙",
            notification_custom = "사용자 위치", no_errors = "오류 없음", copied = "복사됨",
            shortcut_hint = "탭하여 전환 · 길게 눌러 삭제", window_width = "창 너비",
            window_height = "창 높이", text_size = "글자 크기", header_height = "헤더 높이",
            window_padding = "안쪽 여백", item_spacing = "간격", corner_radius = "모서리 반경",
            control_radius = "버튼 반경", row_height = "행 높이", use_stroke = "테두리",
            stroke_width = "테두리 두께", shortcut_width = "패널 너비",
            shortcut_height = "패널 높이", shortcut_columns = "최대 열", shortcut_fold = "접기",
        },
        fr = {
            notice = "Notification", close = "Fermer", show = "Afficher", hide = "Masquer",
            restore = "Restaurer", settings = "Paramètres", shortcuts = "Raccourcis",
            on = "ACTIF", off = "INACTIF", features = "Fonctions", sample_feature = "Fonction d'exemple",
            note = "Note", input_hint = "Saisir puis Entrée", test_notice = "Notification test",
            ready = "Maintien pour épingler · Paramètres", theme = "Thème", language = "Langue",
            hud = "Panneau d'état", display = "Affichage", scale = "Échelle UI",
            appearance = "Apparence", save = "Enregistrer", saved = "Enregistré",
            style_preset = "Style", opacity = "Transparence", reduced_motion = "Réduire les animations",
            shortcut_layout = "Disposition des raccourcis", toggle_panel = "Barre d'état",
            toggle_time = "Heure locale", toggle_uptime = "Durée d'exécution", toggle_errors = "Erreurs",
            toggle_template = "Modèle d'affichage", toggle_extra = "Texte personnalisé",
            toggle_reset_position = "Réinitialiser la position", toggle_clear_errors = "Effacer les erreurs",
            toggle_options = "Réglages d'état", capsule_settings = "Réglages de la capsule",
            toggle_player = "Joueur", toggle_ping = "Latence", toggle_health = "Santé",
            toggle_position = "Position", toggle_account = "Âge du compte", toggle_user_id = "ID utilisateur",
            toggle_member = "Abonnement", toggle_map_name = "Nom de la carte", toggle_max_players = "Joueurs max",
            toggle_joined = "Arrivées", toggle_left = "Départs", toggle_friends = "Amis",
            toggle_fps = "FPS", toggle_memory = "Mémoire", toggle_username = "Nom d'utilisateur",
            toggle_team = "Équipe", toggle_creator = "Créateur", toggle_genre = "Genre",
            toggle_place_version = "Version de la carte", toggle_game_id = "ID du jeu",
            toggle_server_time = "Temps serveur", toggle_platform = "Plateforme",
            toggle_executor = "Exécuteur", toggle_device = "Appareil", toggle_input = "Entrée",
            toggle_resolution = "Résolution", toggle_quality = "Qualité", toggle_locale = "Locale",
            selected_count = "Sélection", open_console = "Ouvrir la console",
            console_opened = "Console ouverte", console_unavailable = "Console indisponible",
            appearance_settings = "Apparence", status_fields = "Champs d'état",
            action_settings = "Actions", status_basic = "Base", status_player = "Joueur",
            status_map = "Carte", status_system = "Système", copy = "Copier",
            load_settings = "Charger", reset_settings = "Réinitialiser",
            defaults_preview = "Défauts appliqués", settings_loaded = "Paramètres chargés",
            copy_player_info = "Copier les infos joueur", player_info_copied = "Copié",
            confirm_title = "Confirmer", confirm_message = "Cette action est irréversible.",
            confirm_action = "Confirmer", cancel = "Annuler", danger_action = "Action dangereuse",
            confirm_done = "Confirmé", label_preview = "Aperçu", notification_center = "Centre",
            notification_top_center = "Haut centre", notification_bottom_center = "Bas centre",
            notification_custom = "Position libre", no_errors = "Aucune erreur", copied = "Copié",
            shortcut_hint = "Toucher pour changer · Maintenir pour retirer",
            window_width = "Largeur", window_height = "Hauteur", text_size = "Taille du texte",
            header_height = "Hauteur d'en-tête", window_padding = "Marge interne",
            item_spacing = "Espacement", corner_radius = "Arrondi", control_radius = "Arrondi bouton",
            row_height = "Hauteur de ligne", use_stroke = "Bordures", stroke_width = "Épaisseur",
            shortcut_width = "Largeur panneau", shortcut_height = "Hauteur panneau",
            shortcut_columns = "Colonnes max", shortcut_fold = "Replier",
        },
        de = {
            notice = "Hinweis", close = "Schließen", show = "Anzeigen", hide = "Ausblenden",
            restore = "Wiederherstellen", settings = "Einstellungen", shortcuts = "Kurzaktionen",
            on = "AN", off = "AUS", features = "Funktionen", sample_feature = "Beispielfunktion",
            note = "Notiz", input_hint = "Eingeben + Enter", test_notice = "Testhinweis",
            ready = "Halten zum Anheften · Einstellungen", theme = "Design", language = "Sprache",
            hud = "Statusleiste", display = "Anzeige", scale = "UI-Skalierung",
            appearance = "Aussehen", save = "Einstellungen speichern", saved = "Gespeichert",
            style_preset = "Stil", opacity = "Transparenz", reduced_motion = "Animationen reduzieren",
            shortcut_layout = "Kurzaktions-Layout", toggle_panel = "Obere Statusleiste",
            toggle_time = "Ortszeit", toggle_uptime = "Laufzeit", toggle_errors = "Fehler",
            toggle_template = "Anzeigevorlage", toggle_extra = "Eigener Text",
            toggle_reset_position = "Position zurücksetzen", toggle_clear_errors = "Fehler löschen",
            toggle_options = "Statuseinstellungen", capsule_settings = "Kapsel-Einstellungen",
            toggle_player = "Spieler", toggle_ping = "Latenz", toggle_health = "Gesundheit",
            toggle_position = "Position", toggle_account = "Kontoalter", toggle_user_id = "Benutzer-ID",
            toggle_member = "Mitgliedschaft", toggle_map_name = "Kartenname", toggle_max_players = "Max. Spieler",
            toggle_joined = "Beigetreten", toggle_left = "Verlassen", toggle_friends = "Freunde",
            toggle_fps = "FPS", toggle_memory = "Speicher", toggle_username = "Benutzername",
            toggle_team = "Team", toggle_creator = "Ersteller", toggle_genre = "Genre",
            toggle_place_version = "Kartenversion", toggle_game_id = "Spiel-ID",
            toggle_server_time = "Serverzeit", toggle_platform = "Plattform",
            toggle_executor = "Executor", toggle_device = "Gerät", toggle_input = "Eingabe",
            toggle_resolution = "Auflösung", toggle_quality = "Qualität", toggle_locale = "Locale",
            selected_count = "Ausgewählt", open_console = "Konsole öffnen",
            console_opened = "Konsole geöffnet", console_unavailable = "Konsole nicht verfügbar",
            appearance_settings = "Aussehen", status_fields = "Statusfelder",
            action_settings = "Aktionen", status_basic = "Basis", status_player = "Spieler",
            status_map = "Karte", status_system = "System", copy = "Kopieren",
            load_settings = "Laden", reset_settings = "Zurücksetzen",
            defaults_preview = "Standardwerte", settings_loaded = "Einstellungen geladen",
            copy_player_info = "Spielerinfo kopieren", player_info_copied = "Kopiert",
            confirm_title = "Bestätigen", confirm_message = "Diese Aktion kann nicht rückgängig gemacht werden.",
            confirm_action = "Bestätigen", cancel = "Abbrechen", danger_action = "Gefährliche Aktion",
            confirm_done = "Bestätigt", label_preview = "Vorschau", notification_center = "Mitte",
            notification_top_center = "Oben Mitte", notification_bottom_center = "Unten Mitte",
            notification_custom = "Freie Position", no_errors = "Keine Fehler", copied = "Kopiert",
            shortcut_hint = "Tippen zum Umschalten · Halten zum Entfernen",
            window_width = "Fensterbreite", window_height = "Fensterhöhe", text_size = "Textgröße",
            header_height = "Kopfzeilenhöhe", window_padding = "Innenabstand",
            item_spacing = "Abstand", corner_radius = "Eckenradius", control_radius = "Button-Radius",
            row_height = "Zeilenhöhe", use_stroke = "Rahmen", stroke_width = "Rahmenbreite",
            shortcut_width = "Panelbreite", shortcut_height = "Panelhöhe",
            shortcut_columns = "Max. Spalten", shortcut_fold = "Einklappen",
        },
        es = {
            notice = "Notificación", close = "Cerrar", show = "Mostrar", hide = "Ocultar",
            restore = "Restaurar", settings = "Ajustes", shortcuts = "Atajos",
            on = "ACTIVADO", off = "DESACTIVADO", features = "Funciones", sample_feature = "Función de ejemplo",
            note = "Nota", input_hint = "Escribe y pulsa Enter", test_notice = "Notificación de prueba",
            ready = "Mantén para fijar · Ajustes", theme = "Tema", language = "Idioma",
            hud = "Panel de estado", display = "Pantalla", scale = "Escala UI",
            appearance = "Apariencia", save = "Guardar ajustes", saved = "Guardado",
            style_preset = "Estilo", opacity = "Transparencia", reduced_motion = "Reducir animaciones",
            shortcut_layout = "Diseño de atajos", toggle_panel = "Barra de estado",
            toggle_time = "Hora local", toggle_uptime = "Tiempo activo", toggle_errors = "Errores",
            toggle_template = "Plantilla de visualización", toggle_extra = "Texto personalizado",
            toggle_reset_position = "Restablecer posición", toggle_clear_errors = "Borrar errores",
            toggle_options = "Ajustes de estado", capsule_settings = "Ajustes de cápsula",
            toggle_player = "Jugador", toggle_ping = "Latencia", toggle_health = "Salud",
            toggle_position = "Posición", toggle_account = "Antigüedad", toggle_user_id = "ID de usuario",
            toggle_member = "Membresía", toggle_map_name = "Nombre del mapa", toggle_max_players = "Jugadores máx.",
            toggle_joined = "Entradas", toggle_left = "Salidas", toggle_friends = "Amigos",
            toggle_fps = "FPS", toggle_memory = "Memoria", toggle_username = "Usuario",
            toggle_team = "Equipo", toggle_creator = "Creador", toggle_genre = "Género",
            toggle_place_version = "Versión del mapa", toggle_game_id = "ID del juego",
            toggle_server_time = "Tiempo del servidor", toggle_platform = "Plataforma",
            toggle_executor = "Ejecutor", toggle_device = "Dispositivo", toggle_input = "Entrada",
            toggle_resolution = "Resolución", toggle_quality = "Calidad", toggle_locale = "Región",
            selected_count = "Seleccionados", open_console = "Abrir consola",
            console_opened = "Consola abierta", console_unavailable = "Consola no disponible",
            appearance_settings = "Apariencia", status_fields = "Campos de estado",
            action_settings = "Acciones", status_basic = "Básico", status_player = "Jugador",
            status_map = "Mapa", status_system = "Sistema", copy = "Copiar",
            load_settings = "Cargar ajustes", reset_settings = "Restablecer",
            defaults_preview = "Valores por defecto", settings_loaded = "Ajustes cargados",
            copy_player_info = "Copiar info del jugador", player_info_copied = "Copiado",
            confirm_title = "Confirmar", confirm_message = "Esta acción no se puede deshacer.",
            confirm_action = "Confirmar", cancel = "Cancelar", danger_action = "Acción peligrosa",
            confirm_done = "Confirmado", label_preview = "Vista previa", notification_center = "Centro",
            notification_top_center = "Centro superior", notification_bottom_center = "Centro inferior",
            notification_custom = "Posición libre", no_errors = "Sin errores", copied = "Copiado",
            shortcut_hint = "Toca para cambiar · Mantén para quitar",
            window_width = "Ancho de ventana", window_height = "Alto de ventana", text_size = "Tamaño de texto",
            header_height = "Alto del encabezado", window_padding = "Margen interior",
            item_spacing = "Espaciado", corner_radius = "Radio de esquina", control_radius = "Radio de botón",
            row_height = "Alto de fila", use_stroke = "Bordes", stroke_width = "Grosor del borde",
            shortcut_width = "Ancho del panel", shortcut_height = "Alto del panel",
            shortcut_columns = "Columnas máx.", shortcut_fold = "Plegar",
        },
        ru = {
            notice = "Уведомление", close = "Закрыть", show = "Показать", hide = "Скрыть",
            restore = "Восстановить", settings = "Настройки", shortcuts = "Быстрые действия",
            on = "ВКЛ", off = "ВЫКЛ", features = "Функции", sample_feature = "Пример функции",
            note = "Заметка", input_hint = "Введите и нажмите Enter", test_notice = "Тестовое уведомление",
            ready = "Удерживайте для закрепления · Настройки", theme = "Тема", language = "Язык",
            hud = "Панель состояния", display = "Экран", scale = "Масштаб UI",
            appearance = "Внешний вид", save = "Сохранить настройки", saved = "Сохранено",
            style_preset = "Стиль", opacity = "Прозрачность", reduced_motion = "Меньше анимации",
            shortcut_layout = "Раскладка действий", toggle_panel = "Верхняя панель",
            toggle_time = "Местное время", toggle_uptime = "Время работы", toggle_errors = "Ошибки",
            toggle_template = "Шаблон отображения", toggle_extra = "Свой текст",
            toggle_reset_position = "Сбросить позицию", toggle_clear_errors = "Очистить ошибки",
            toggle_options = "Настройки состояния", capsule_settings = "Настройки капсулы",
            toggle_player = "Игрок", toggle_ping = "Задержка", toggle_health = "Здоровье",
            toggle_position = "Позиция", toggle_account = "Возраст аккаунта", toggle_user_id = "ID игрока",
            toggle_member = "Подписка", toggle_map_name = "Название карты", toggle_max_players = "Макс. игроков",
            toggle_joined = "Вошли", toggle_left = "Вышли", toggle_friends = "Друзья",
            toggle_fps = "FPS", toggle_memory = "Память", toggle_username = "Имя игрока",
            toggle_team = "Команда", toggle_creator = "Автор", toggle_genre = "Жанр",
            toggle_place_version = "Версия карты", toggle_game_id = "ID игры",
            toggle_server_time = "Время сервера", toggle_platform = "Платформа",
            toggle_executor = "Исполнитель", toggle_device = "Устройство", toggle_input = "Ввод",
            toggle_resolution = "Разрешение", toggle_quality = "Качество", toggle_locale = "Локаль",
            selected_count = "Выбрано", open_console = "Открыть консоль",
            console_opened = "Консоль открыта", console_unavailable = "Консоль недоступна",
            appearance_settings = "Внешний вид", status_fields = "Поля состояния",
            action_settings = "Действия", status_basic = "Основные", status_player = "Игрок",
            status_map = "Карта", status_system = "Система", copy = "Копировать",
            load_settings = "Загрузить", reset_settings = "Сбросить",
            defaults_preview = "По умолчанию", settings_loaded = "Настройки загружены",
            copy_player_info = "Копировать данные игрока", player_info_copied = "Скопировано",
            confirm_title = "Подтвердить", confirm_message = "Это действие нельзя отменить.",
            confirm_action = "Подтвердить", cancel = "Отмена", danger_action = "Опасное действие",
            confirm_done = "Подтверждено", label_preview = "Просмотр", notification_center = "Центр",
            notification_top_center = "Сверху по центру", notification_bottom_center = "Снизу по центру",
            notification_custom = "Свободная позиция", no_errors = "Ошибок нет", copied = "Скопировано",
            shortcut_hint = "Нажмите для переключения · Удерживайте для удаления",
            window_width = "Ширина окна", window_height = "Высота окна", text_size = "Размер текста",
            header_height = "Высота заголовка", window_padding = "Внутренний отступ",
            item_spacing = "Интервал", corner_radius = "Радиус углов", control_radius = "Радиус кнопки",
            row_height = "Высота строки", use_stroke = "Обводка", stroke_width = "Толщина обводки",
            shortcut_width = "Ширина панели", shortcut_height = "Высота панели",
            shortcut_columns = "Макс. столбцов", shortcut_fold = "Свернуть",
        },
        ["zh-tw"] = {
            toggle_panel = "頂部狀態",
            header_height = "標題高度",
            appearance_settings = "外觀設定",
            toggle_place = "地圖編號",
            popup_position = "彈窗位置",
            no_errors = "暫無錯誤",
            settings_loaded = "設定載入",
            style_preset = "外觀預設",
            section_appearance = "### 外觀設定",
            ready = "長按收藏 · 點開設定",
            toggle_user_id = "使用者編號",
            toggle_account = "賬號年齡",
            cancel = "取消操作",
            status_map = "地圖服務",
            multi_dropdown = "多選下拉",
            player_info_copied = "複製成功",
            toggle_template = "顯示模板",
            toggle_quality = "畫質等級",
            all_enabled = "狀態全開",
            popup_width = "彈窗寬度",
            hud = "功能面板",
            open_console = "開啟控制檯",
            notification_center = "居中顯示",
            close = "關閉介面",
            defaults_preview = "預設已用",
            toggle_reset_done = "重置完成",
            toggle_players = "玩家數量",
            toggle_clear_errors = "清零報錯",
            toggle_time = "本地時間",
            toggle_position = "座標位置",
            sample_feature = "示例功能",
            theme = "主題樣式",
            toggle_left = "累計退出",
            control_radius = "按鈕圓角",
            invalid_layout = "佈局無效",
            confirm_message = "此操作不可撤銷。",
            reduced_motion = "減少動畫",
            action_settings = "操作管理",
            window_padding = "視窗邊距",
            copy = "複製",
            section_advanced = "### 高階元件",
            toggle_executor = "執行器名",
            section_danger = "### 危險操作",
            appearance = "外觀設定",
            toggle_friends = "同服好友",
            settings = "介面設定",
            row_height = "按鈕高度",
            toggle_member = "會員狀態",
            restore = "恢復介面",
            toggle_team = "隊伍名稱",
            toggle_memory = "記憶體佔用",
            enabled_features = "啟用功能",
            toggle_max_players = "最大玩家",
            popup_size = "彈窗尺寸",
            strength = "功能強度",
            button_sample = "示例按鈕",
            notification_top_center = "上方居中",
            status_basic = "基礎顯示",
            rich_text_demo = "**粗體** · ~~刪除線~~ · [color=#FF5555]彩色[/color]",
            show = "顯示介面",
            on = "開啟狀態",
            toggle_locale = "系統語言",
            toggle_input = "輸入方式",
            label_preview = "標籤預覽",
            toggle_joined = "累計加入",
            hud_position = "面板位置",
            language = "介面語言",
            item_spacing = "按鈕間距",
            utilities = "工具示例",
            toggle_errors = "錯誤數量",
            keybind_sample = "按鍵繫結",
            input_hint = "輸入回車",
            confirm_done = "確認完成",
            hide = "隱藏介面",
            toggle_ping = "網路延遲",
            capsule_settings = "膠囊設定",
            corner_radius = "視窗圓角",
            capsule_text_color = "文字顏色",
            window_width = "視窗寬度",
            use_stroke = "顯示描邊",
            window_height = "視窗高度",
            selected_count = "已選數量",
            shortcut_height = "面板高度",
            section_basic = "### 基礎控制元件",
            saved = "儲存成功",
            stroke_width = "描邊粗細",
            opacity = "透明程度",
            test_notice = "測試通知",
            copied = "複製成功",
            second_feature = "第二功能",
            save = "儲存設定",
            off = "關閉狀態",
            toggle_player = "玩家名稱",
            toggle_reset_position = "重置位置",
            load_settings = "載入設定",
            toggle_place_version = "地圖版本",
            clipboard_unavailable = "剪貼簿不可用，報告仍在 GetErrors()。",
            toggle_fps = "幀率數值",
            toggle_platform = "執行平臺",
            shortcuts = "快捷功能",
            shortcut_layout = "快捷排版",
            text_size = "文字大小",
            notification_bottom_center = "下方居中",
            toggle_extra = "附加文字",
            second_panel = "附加面板",
            capsule_value_color = "數值顏色",
            destroy_panel = "銷燬面板",
            custom_dialog = "高階彈窗",
            confirm_dialog = "確認彈窗",
            confirm_action = "確認執行",
            divider_preview = "分隔線條",
            toggle_server_time = "開服時長",
            toggle_username = "玩家賬號",
            shortcut_width = "面板寬度",
            toggle_health = "生命狀態",
            section_behavior = "### 行為設定",
            section_choice = "### 選擇控制元件",
            notice = "系統通知",
            danger_action = "危險操作",
            confirm_title = "確認操作",
            section_notifications = "### 通知演示",
            reset_settings = "恢復預設",
            console_unavailable = "控制檯不可",
            status_system = "系統資訊",
            status_player = "玩家資訊",
            status_fields = "狀態欄位",
            console_opened = "控制檯已開",
            enable_all = "一鍵全開",
            toggle_resolution = "螢幕尺寸",
            shortcut_columns = "最多列數",
            copy_player_info = "複製資料",
            popup_height = "彈窗高度",
            display = "螢幕適配",
            toggle_game_id = "遊戲編號",
            toggle_genre = "地圖型別",
            toggle_job = "工作編號",
            toggle_creator = "地圖作者",
            features = "快捷功能",
            toggle_map_name = "地圖名稱",
            shortcut_hint = "輕點切換 · 長按移除",
            section_shortcuts = "### 快捷配置",
            ui_parent = "介面父級",
            toggle_hint = "右側開啟設定",
            toggle_options = "狀態設定",
            toggle_template_hint = "模板佔位符：{time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            toggle_uptime = "執行時間",
            note = "備註說明",
            shortcut_fold = "摺疊面板",
            section_interaction = "### 互動彈窗",
            toggle_device = "裝置型別",
            notification_custom = "自由位置",
            copy_error = "複製錯誤",
            popup_duration = "顯示時長",
            auto_copy = "自動複製",
            scale = "介面縮放",
        },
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
            if value:find("tw", 1, true) or value:find("hk", 1, true)
                or value:find("mo", 1, true) or value:find("hant", 1, true)
            then
                return "zh-tw"
            end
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
            value = "zh-tw"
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
