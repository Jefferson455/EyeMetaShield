//
//  MetadataAnalyzer.swift
//  EyeMetaShield
//
//  Created by Jefferson Guzman on 11/06/26.
//

import Foundation
import ImageIO

// Este struct representa el resultado completo del análisis.
// Es decir: después de analizar una foto, queremos devolver dos cosas:
// 1. La lista de metadatos encontrados.
// 2. El nivel de riesgo calculado.
struct MetadataAnalysisResult {
    
    // Lista de metadatos encontrados en la imagen.
    let items: [MetadataItem]
    
    // Nivel de riesgo: bajo, medio o alto.
    let riskLevel: RiskLevel
    
    // Hallazgos interpretados de privacidad/ciberseguridad.
    let findings: [PrivacyFinding]
}

// Este servicio contiene toda la lógica de análisis de metadatos.
// La idea es que la pantalla ContentView no tenga que saber cómo funciona ImageIO.
// ContentView solo le pasa la imagen como Data y recibe un resultado.
struct MetadataAnalyzer {
    
    // Función principal del servicio.
    // Recibe la imagen en formato Data, analiza sus metadatos y devuelve un resultado.
    static func analyze(imageData: Data) -> MetadataAnalysisResult? {
        
        // CGImageSourceCreateWithData intenta interpretar los bytes como una imagen.
        // Si falla, significa que ImageIO no pudo crear una fuente válida.
        guard let imageSource = CGImageSourceCreateWithData(imageData as CFData, nil) else {
            return nil
        }
        
        // CGImageSourceCopyPropertiesAtIndex lee las propiedades/metadatos de la imagen.
        // El índice 0 significa: leer la primera imagen dentro del archivo.
        guard let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [String: Any] else {
            return nil
        }
        
        // Convertimos la metadata anidada en una lista plana.
        let metadataItems = flattenMetadata(dictionary: properties)

        // Calculamos el riesgo general.
        let riskLevel = calculateRisk(from: properties)

        // Generamos hallazgos explicados para el usuario.
        let findings = generatePrivacyFindings(from: metadataItems)

        // Devolvemos todo empaquetado.
        return MetadataAnalysisResult(
            items: metadataItems,
            riskLevel: riskLevel,
            findings: findings
        )
    }
    
    // Esta función convierte un diccionario anidado en una lista plana.
    //
    // Ejemplo de entrada:
    // {
    //   "{Exif}": {
    //      "DateTimeOriginal": "2026:06:11"
    //   }
    // }
    //
    // Ejemplo de salida:
    // {Exif}.DateTimeOriginal -> 2026:06:11
    private static func flattenMetadata(dictionary: [String: Any], prefix: String = "") -> [MetadataItem] {
        
        // Aquí guardaremos todos los metadatos encontrados.
        var result: [MetadataItem] = []
        
        // Recorremos las llaves del diccionario en orden alfabético
        // para que la lista se vea más organizada.
        for key in dictionary.keys.sorted() {
            
            // Obtenemos el valor asociado a esa llave.
            let value = dictionary[key]
            
            // Si estamos dentro de una categoría, agregamos el prefijo.
            // Ejemplo:
            // prefix = "{Exif}"
            // key = "DateTimeOriginal"
            // cleanKey = "{Exif}.DateTimeOriginal"
            let cleanKey = prefix.isEmpty ? key : "\(prefix).\(key)"
            
            // Si el valor es otro diccionario, entramos a analizarlo también.
            // Esto se llama recursividad.
            if let nestedDictionary = value as? [String: Any] {
                result.append(
                    contentsOf: flattenMetadata(
                        dictionary: nestedDictionary,
                        prefix: cleanKey
                    )
                )
            } else {
                // Si el valor no es otro diccionario, ya es un dato final.
                // Lo convertimos a texto para poder mostrarlo en pantalla.
                let item = MetadataItem(
                    key: cleanKey,
                    value: "\(value ?? "Sin valor")"
                )
                
                result.append(item)
            }
        }
        
        // Devolvemos la lista final de metadatos.
        return result
    }
    
    // Esta función calcula el riesgo de privacidad de la imagen.
    // Por ahora usamos una lógica sencilla:
    // - Si tiene GPS: riesgo alto.
    // - Si tiene modelo de cámara/software/lente: riesgo medio.
    // - Si no tiene datos sensibles evidentes: riesgo bajo.
    private static func calculateRisk(from properties: [String: Any]) -> RiskLevel {
        
        // Convertimos todos los metadatos en una lista plana
        // y pasamos las llaves a minúsculas para buscar más fácil.
        let keys = flattenMetadata(dictionary: properties).map { item in
            item.key.lowercased()
        }
        
        // Revisamos si alguna llave contiene "gps".
        let hasGPS = keys.contains { key in
            key.contains("gps")
        }
        
        // Revisamos si hay información técnica del dispositivo o cámara.
        let hasCameraInfo = keys.contains { key in
            key.contains("model") ||
            key.contains("make") ||
            key.contains("lens") ||
            key.contains("software")
        }
        
        // Si hay GPS, lo consideramos alto riesgo.
        if hasGPS {
            return .high
        }
        
        // Si hay información de cámara/dispositivo, riesgo medio.
        if hasCameraInfo {
            return .medium
        }
        
        // Si no encontramos nada sensible evidente, riesgo bajo.
        return .low
    }
    
    // Esta función genera hallazgos de privacidad a partir de los metadatos.
    // En vez de mostrar solamente datos técnicos, traduce esos datos a riesgos claros.
    private static func generatePrivacyFindings(from items: [MetadataItem]) -> [PrivacyFinding] {
        
        // Aquí guardaremos todos los hallazgos encontrados.
        var findings: [PrivacyFinding] = []
        
        // Convertimos las llaves a minúsculas para comparar más fácil.
        let keys = items.map { item in
            item.key.lowercased()
        }
        
        // 1. Detectar GPS
        // Si alguna llave contiene "gps", asumimos que hay datos de ubicación.
        let hasGPS = keys.contains { key in
            key.contains("gps")
        }
        
        if hasGPS {
            findings.append(
                PrivacyFinding(
                    title: "GPS detectado",
                    description: "La foto contiene datos de ubicación. Si la compartes, podrías revelar dónde fue tomada.",
                    iconName: "location.fill",
                    riskLevel: .high
                )
            )
        }
        
        // 2. Detectar fecha original
        // DateTimeOriginal suele indicar cuándo fue tomada la imagen.
        let hasOriginalDate = keys.contains { key in
            key.contains("datetimeoriginal") || key.contains("date")
        }
        
        if hasOriginalDate {
            findings.append(
                PrivacyFinding(
                    title: "Fecha detectada",
                    description: "La foto puede revelar cuándo fue tomada. Esto puede exponer hábitos, horarios o contexto personal.",
                    iconName: "calendar",
                    riskLevel: .medium
                )
            )
        }
        
        // 3. Detectar modelo del dispositivo
        // Model, Make o Lens pueden revelar el celular/cámara/lente.
        let hasDeviceInfo = keys.contains { key in
            key.contains("model") ||
            key.contains("make") ||
            key.contains("lens")
        }
        
        if hasDeviceInfo {
            findings.append(
                PrivacyFinding(
                    title: "Dispositivo detectado",
                    description: "La imagen puede revelar el modelo del celular, cámara o lente usado para tomarla.",
                    iconName: "iphone",
                    riskLevel: .medium
                )
            )
        }
        
        // 4. Detectar software
        // Software puede revelar con qué sistema o app fue procesada la imagen.
        let hasSoftwareInfo = keys.contains { key in
            key.contains("software")
        }
        
        if hasSoftwareInfo {
            findings.append(
                PrivacyFinding(
                    title: "Software detectado",
                    description: "La foto puede revelar el software o sistema usado para crear o editar la imagen.",
                    iconName: "gearshape.fill",
                    riskLevel: .medium
                )
            )
        }
        
        // 5. Si no hay hallazgos claros, agregamos uno informativo.
        if findings.isEmpty {
            findings.append(
                PrivacyFinding(
                    title: "Sin hallazgos sensibles evidentes",
                    description: "No se detectaron datos de ubicación, dispositivo o fecha sensible en los metadatos analizados.",
                    iconName: "checkmark.shield.fill",
                    riskLevel: .low
                )
            )
        }
        
        // Devolvemos la lista final.
        return findings
    }
}
