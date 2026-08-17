import Foundation

enum WeatherCodeFormatter {

    static func description(for code: Int) -> String {
        switch code {

        case 0:
            return "Despejado"

        case 1, 2:
            return "Parcialmente nublado"

        case 3:
            return "Nublado"

        case 45, 48:
            return "Niebla"

        case 51, 53, 55:
            return "Llovizna"

        case 61, 63, 65:
            return "Lluvia"

        case 71, 73, 75:
            return "Nieve"

        case 80, 81, 82:
            return "Chubascos"

        case 95, 96, 99:
            return "Tormenta"

        default:
            return "Desconocido"
        }
    }

    static func isSevere(code: Int) -> Bool {
        switch code {
        case 61, 63, 65, 71, 73, 75, 80, 81, 82, 95, 96, 99:
            return true

        default:
            return false
        }
    }
}
