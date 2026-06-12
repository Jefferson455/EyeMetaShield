//
//  RiskLevel.swift
//  EyeMetaShield
//
//  Created by Jefferson Guzman on 11/06/26.
//

import SwiftUI

// Este enum representa el nivel de riesgo de privacidad
// según los metadatos encontrados en una foto.
enum RiskLevel: String {
    
    // Tipos de riesgos.
    case low = "Bajo" //No se encontró información sensible
    
    
    case medium = "Medio" // Se encontró datos técnicos como modelo de cámara o software.
    
    
    case high = "Alto" // Se encontró datos sensibles como ubicación GPS.
    
    // Texto que se muestra en el card de riesgo.
    var description: String {
        switch self {
        case .low:
            return "No se encontraron datos sensibles evidentes en tu imagen."
            
        case .medium:
            return "La imagen contiene información técnica que podría revelar detalles del dispositivo."
            
        case .high:
            return "La imagen contiene información sensible como GPS, ubicación o datos del dispositivo. Ten cuidado antes de compartirla."
        }
    }
    
    // Color asociado al nivel de riesgo.
    // Verde: bajo
    // Amarillo: medio
    // Rojo: alto
    var color: Color {
        switch self {
        case .low:
            return .green
            
        case .medium:
            return .yellow
            
        case .high:
            return .red
        }
    }
}
