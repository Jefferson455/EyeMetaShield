//
//  PrivacyFinding.swift
//  EyeMetaShield
//
//  Created by Jefferson Guzman on 12/06/26.
//
// Este modelo representa un hallazgo de privacidad detectado en la foto.
// Un hallazgo no es simplemente metadata cruda.
// Es una interpretación de seguridad para el usuario.
import SwiftUI

struct PrivacyFinding: Identifiable {
    let id = UUID() //Identificador unico que necesita para escribir cada lista con ForEach
    let title: String //Explicación del riesgo
    let description: String
    let iconName: String //Nombre del icono que se va a mostrar en pantalla
    let riskLevel: RiskLevel
}
