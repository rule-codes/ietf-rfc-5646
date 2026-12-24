extension IETF.RFC.`5646`.Tag {

    @frozen public enum Grandfathered: String, CaseIterable, Sendable {
        case enGBOed = "en-GB-oed"
        case iAmi = "i-ami"
        case iBnn = "i-bnn"
        case iDefault = "i-default"
        case iEnochian = "i-enochian"
        case iHak = "i-hak"
        case iKlingon = "i-klingon"
        case iLux = "i-lux"
        case iMingo = "i-mingo"
        case iNavajo = "i-navajo"
        case iPwn = "i-pwn"
        case iTao = "i-tao"
        case iTay = "i-tay"
        case iTsu = "i-tsu"
        case sgnBEFR = "sgn-BE-FR"
        case sgnBENL = "sgn-BE-NL"
        case sgnCHDE = "sgn-CH-DE"
        case artLojban = "art-lojban"
        case celGaulish = "cel-gaulish"
        case noBok = "no-bok"
        case noNyn = "no-nyn"
        case zhGuoyu = "zh-guoyu"
        case zhHakka = "zh-hakka"
        case zhMin = "zh-min"
        case zhMinNan = "zh-min-nan"
        case zhXiang = "zh-xiang"
    }
}

extension IETF.RFC.`5646`.Tag.Grandfathered {

    public init?(_ text: some StringProtocol) {
        guard text.utf8.count <= 11 else { return nil }
        switch text.lowercased() {
        case "en-gb-oed": self = .enGBOed
        case "i-ami": self = .iAmi
        case "i-bnn": self = .iBnn
        case "i-default": self = .iDefault
        case "i-enochian": self = .iEnochian
        case "i-hak": self = .iHak
        case "i-klingon": self = .iKlingon
        case "i-lux": self = .iLux
        case "i-mingo": self = .iMingo
        case "i-navajo": self = .iNavajo
        case "i-pwn": self = .iPwn
        case "i-tao": self = .iTao
        case "i-tay": self = .iTay
        case "i-tsu": self = .iTsu
        case "sgn-be-fr": self = .sgnBEFR
        case "sgn-be-nl": self = .sgnBENL
        case "sgn-ch-de": self = .sgnCHDE
        case "art-lojban": self = .artLojban
        case "cel-gaulish": self = .celGaulish
        case "no-bok": self = .noBok
        case "no-nyn": self = .noNyn
        case "zh-guoyu": self = .zhGuoyu
        case "zh-hakka": self = .zhHakka
        case "zh-min": self = .zhMin
        case "zh-min-nan": self = .zhMinNan
        case "zh-xiang": self = .zhXiang
        default: return nil
        }
    }

    public var isRegular: Bool {
        switch self {
        case .artLojban, .celGaulish, .noBok, .noNyn, .zhGuoyu, .zhHakka, .zhMin, .zhMinNan, .zhXiang: true
        case .enGBOed, .iAmi, .iBnn, .iDefault, .iEnochian, .iHak, .iKlingon, .iLux, .iMingo, .iNavajo, .iPwn, .iTao, .iTay, .iTsu, .sgnBEFR, .sgnBENL, .sgnCHDE: false
        }
    }
}

extension IETF.RFC.`5646`.Tag.Grandfathered: CustomStringConvertible {
    public var description: String { rawValue }
}
