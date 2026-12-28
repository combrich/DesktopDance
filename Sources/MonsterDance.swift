/// 小怪兽舞：多个桌面图标拼成一只大怪兽，前 28 拍参考舞蹈视频，后 28 拍参考篮球动作数据。
/// 不再使用角色精灵条；这里只保留节拍常量和内置角色名单。
enum MonsterDanceClip {
    static let roundBeats = 28
    static let loopBeats = 56

    static let roles: [String] = [
        "momo", "jiongx3", "futa", "bomb", "topone", "happy", "superman", "dontworry",
        "shalala", "hothot", "brando", "lyingfruit", "delay", "wifi", "open", "dj",
        "rabbittwo", "goodbye", "relax", "soeasy", "okk", "welcome", "sulong", "baobaosulong",
        "wang_sulong_city_guardian", "romancheng_city", "sulong_beach", "sulong_papapa", "sulong_book",
    ]
}
