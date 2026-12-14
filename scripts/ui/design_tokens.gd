extends RefCounted
class_name DesignTokens

const SKY := {"50":"#F1F2F6","100":"#DCDFEA","200":"#BDC3D6","300":"#97A0BF","400":"#707DA7","500":"#516194","600":"#44517D","700":"#374268","800":"#2B3453","900":"#202740"}
const PERIWINKLE := {"50":"#F4F5F9","100":"#E4E6EF","200":"#CCD0E1","300":"#AFB5D0","400":"#9299BF","500":"#7A83B1","600":"#666D96","700":"#53597E","800":"#414666","900":"#303450"}
const LILAC := {"50":"#F7F6F7","100":"#EBE8EC","200":"#D9D3DB","300":"#C4B9C7","400":"#AEA0B2","500":"#9C8BA1","600":"#837488","700":"#6C5F72","800":"#554A5B","900":"#413747"}
const GLOW := {"50":"#FEF7EA","100":"#FCF2E1","200":"#F9EAD5","300":"#F6DFC6","400":"#F3D5B7","500":"#F0CDAB","600":"#C8A98D","700":"#A48971","800":"#7F6856","900":"#5E4B3D"}
const SLATE := {"50":"#F0F0F1","100":"#D9D9DC","200":"#B6B6BC","300":"#8C8C95","400":"#62626F","500":"#403F4F","600":"#373744","700":"#2F2F3A","800":"#272730","900":"#1F2127"}
const LIGHT := {
    "glass_fill":"#7C74AB","glass_fill_alpha":0.52,"glass_fill_strong":"#4A4F7E","glass_strong_alpha":0.72,
    "glass_border":"#FFF8E6","glass_border_alpha":0.60,"glass_highlight":"#FFFFFF","glass_highlight_alpha":0.35,
    "text_primary":"#FFF9EC","text_secondary":"#E4E6EF","text_muted":"#BDC3D6",
    "accent":"#F0CDAB","accent_bright":"#FCF4CC","accent_pressed":"#C8A98D","focus_ring":"#FCF4CC",
    "scrim":"#17191D","background":"#516194","dashboard_bg":"#17191D","dashboard_panel":"#25293D",
    "dashboard_panel_raised":"#2B3453","dashboard_panel_hover":"#414666","dashboard_text":"#FFF9EC",
    "dashboard_muted":"#BDC3D6","dashboard_accent":"#F0CDAB","dashboard_violet":"#7C74AB"
}
const DARK := {
    "glass_fill":"#2B3453","glass_fill_alpha":0.55,"glass_fill_strong":"#202740","glass_strong_alpha":0.80,
    "glass_border":"#F0CDAB","glass_border_alpha":0.35,"glass_highlight":"#FFFFFF","glass_highlight_alpha":0.28,
    "text_primary":"#F4EFE4","text_secondary":"#CCD0E1","text_muted":"#97A0BF",
    "accent":"#E5BF9C","accent_bright":"#F9EAD5","accent_pressed":"#A48971","focus_ring":"#F9EAD5",
    "scrim":"#17191D","background":"#25293D","dashboard_bg":"#17191D","dashboard_panel":"#202740",
    "dashboard_panel_raised":"#2B3453","dashboard_panel_hover":"#414666","dashboard_text":"#F4EFE4",
    "dashboard_muted":"#97A0BF","dashboard_accent":"#E5BF9C","dashboard_violet":"#2B3453"
}
const STATUS := {"success":"#8BC8B6","warning":"#F0CDAB","danger":"#D98C8C","info":"#8BB8DC"}
const ANCHORS := {
    "sky_blue":"#516194","sky_top":"#435993","periwinkle":"#7A83B1","lilac_mist":"#9C8BA1",
    "dusty_mauve":"#B09DAF","rose_cloud":"#D3B1AB","peach_gold":"#F0CDAB","horizon":"#EDC49F",
    "sun_cream":"#FCF4CC","shadow_slate":"#403F4F","stone":"#453A3B","banner_navy":"#25293D",
    "near_black":"#17191D","glass_violet":"#7C74AB","glass_edge":"#656291","loading_fill":"#DACABC","loading_track":"#787BAE"
}
const MOTION := {"press":0.12,"hover":0.15,"page":0.25,"theme":0.20,"loading_minimum":2.5}
const LAYOUT := {
    "safe_margin":24.0,
    "settings_rail_width":76.0,
    "settings_category_width":200.0,
    "settings_gap":16.0,
    "wide_phone_aspect":2.25,
    "reference_aspect":16.0 / 9.0,
    "progress_height":20.0,
    "progress_left_inset":13.0,
    "progress_right_inset":15.0
}
const STROKES := {
    "progress_track":1.4,
    "progress_fill":2.2,
    "progress_arrow":1.1,
    "progress_star":1.25,
    "progress_star_detail":0.8
}
const RADII := {"panel":20,"card":16,"field":12,"button":999,"dialog":22}
const SPACING := {"xs":4,"sm":8,"md":12,"lg":18,"xl":24,"xxl":32}
const FONT_SIZES := {"caption":11,"body":14,"body_large":16,"subheading":20,"heading":28,"display":42}
const FONT_PATHS := {
    "title":"res://assets/fonts/Cinzel-Variable.ttf",
    "menu":"res://assets/fonts/CormorantGaramond-Italic-Variable.ttf",
    "body":"res://assets/fonts/Inter-Variable.ttf"
}
const ICON_NAMES := ["feather_quill","sparkle","gear","exit","back_arrow","search","play","pause","fast_forward","history_clock","save","load","book","user","image","plus","trash","pencil","check","close","chevron","fullscreen","home","compass_star"]

static func color_for(name: String, theme_name: String = "Light") -> Color:
    var source: Dictionary = DARK if theme_name == "Dark" else LIGHT
    var hex: String = str(source.get(name, ANCHORS.get(name, STATUS.get(name, "#FFFFFF"))))
    return Color(hex)

static func ramp(name: String) -> Dictionary:
    match name.to_upper():
        "SKY": return SKY.duplicate(true)
        "PERIWINKLE": return PERIWINKLE.duplicate(true)
        "LILAC": return LILAC.duplicate(true)
        "GLOW": return GLOW.duplicate(true)
        "SLATE": return SLATE.duplicate(true)
    return {}
