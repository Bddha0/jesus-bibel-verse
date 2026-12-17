import Foundation

/// Eingebauter KI-Schlüssel. Wird beim Bau aus dem GitHub-Geheimnis GEMINI_API_KEY erzeugt.
/// Ohne Geheimnis leer – dann kann man den Schlüssel in der App eintragen.
enum BuiltInKey {
    static var value: String? { nil }
}
