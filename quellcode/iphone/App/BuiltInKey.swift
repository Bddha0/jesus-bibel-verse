import Foundation

/// Eingebauter KI-Schlüssel. Diese Datei wird beim Bau bei GitHub aus dem
/// geheimen Wert GEMINI_API_KEY erzeugt (nur verschleiert, nie im Klartext im Code).
/// Ohne Geheimnis bleibt sie leer – dann kann man den Schlüssel in der App eintragen.
enum BuiltInKey {
    static var value: String? { nil }
}
