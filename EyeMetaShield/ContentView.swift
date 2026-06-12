//
//  MetadataItem.swift
//  EyeMetaShield
//
//  Created by Jefferson Guzman on 11/06/26.
//


//
//  ContentView.swift
//  EyeMetaShield
//
//  Created by Jefferson Guzman on 11/06/26.
//

import SwiftUI
import PhotosUI
import ImageIO

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: Image?
    @State private var metadataItems:[MetadataItem] = []
    @State private var riskLevel: RiskLevel = .low
    @State private var privacyFindings: [PrivacyFinding] = []
    @State private var statusMessage = "Selecciona una imagen para analizar los metadatos."
    // Lista de hallazgos de privacidad detectados.
    // Ejemplo: GPS detectado, fecha detectada, dispositivo detectado.
    
    
    var body: some View {
        NavigationStack{
            ZStack{
                LinearGradient(
                    colors:[
                        Color.black,
                        Color(red: 0.04, green: 0.08, blue: 0.13)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 22){
                        
                        headerView
                        
                        photoPickerButton
                        
                        imagePreview
                        
                        riskCard

                        privacyFindingsList

                        metadataList
                        
                    }
                    .padding()
                }
            }
            .navigationTitle("EyeMetaShield")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedItem){ _, newItem in
                Task{
                    await loadSelectedPhoto(from: newItem)
                }
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 10) {
            Text("EyeMetaShield")
                .font(.system(size: 34, weight: .black, design: .monospaced))
                .foregroundStyle(.green)
                .shadow(color: .green.opacity(0.7), radius: 10)
            
            Text("Analizador de metadatos EXIF para privacidad y ciberseguridad.")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
    }
    
    private var photoPickerButton: some View {
        PhotosPicker(
            selection: $selectedItem,
            matching: .images
        ) {
            HStack {
                Image(systemName: "photo.on.rectangle.angled")
                Text("Seleccionar foto")
            }
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    private var imagePreview: some View {
        Group {
            if let selectedImage {
                selectedImage
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.green.opacity(0.5), lineWidth: 1)
                    )
            } else {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 180)
                    .overlay {
                        VStack(spacing: 10) {
                            Image(systemName: "lock.shield")
                                .font(.system(size: 42))
                                .foregroundStyle(.green)
                            
                            Text(statusMessage)
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.75))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
            }
        }
    }
    
    private var riskCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nivel de riesgo")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.7))
            
            HStack {
                Circle()
                    .fill(riskLevel.color)
                    .frame(width: 14, height: 14)
                
                Text(riskLevel.rawValue)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(riskLevel.color)
            }
            
            Text(riskLevel.description)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(riskLevel.color.opacity(0.5), lineWidth: 1)
        )
    }
    
    private var metadataList: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Metadatos encontrados")
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            
            if metadataItems.isEmpty {
                Text("Aún no hay metadatos para mostrar.")
                    .foregroundStyle(.white.opacity(0.7))
            } else {
                ForEach(metadataItems) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.key)
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(.green)
                        
                        Text(item.value)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.88))
                            .textSelection(.enabled)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func loadSelectedPhoto(from item: PhotosPickerItem?) async {
        guard let item else {
            return
        }
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                statusMessage = "No se pudo cargar la imagen."
                return
            }
            
            if let uiImage = UIImage(data: data) {
                selectedImage = Image(uiImage: uiImage)
            }
            
            analyzeMetadata(from: data)
            
        } catch {
            statusMessage = "Error al leer la foto: \(error.localizedDescription)"
        }
    }
    
    // Esta función recibe la imagen en Data y le pide al servicio MetadataAnalyzer
    // que haga el análisis técnico.
    // ContentView ya no analiza directamente; solo recibe el resultado y actualiza la pantalla.
    // Esta función recibe la imagen en Data y le pide al servicio MetadataAnalyzer
    // que haga el análisis técnico.
    // ContentView no analiza directamente; solo recibe el resultado y actualiza la pantalla.
    private func analyzeMetadata(from imageData: Data) {
        
        // Limpiamos datos anteriores antes de analizar una nueva foto.
        metadataItems.removeAll()
        privacyFindings.removeAll()
        riskLevel = .low
        
        // Llamamos al servicio de análisis.
        guard let result = MetadataAnalyzer.analyze(imageData: imageData) else {
            statusMessage = "No se encontraron metadatos o no se pudo analizar la imagen."
            return
        }
        
        // Actualizamos la lista de metadatos técnicos.
        metadataItems = result.items
        
        // Actualizamos los hallazgos de privacidad.
        privacyFindings = result.findings
        
        // Actualizamos el nivel de riesgo general.
        riskLevel = result.riskLevel
        
        // Mostramos estado final.
        statusMessage = "Análisis completado."
    }
    
       
    // Esta vista muestra los hallazgos de privacidad detectados.
    // Aquí ya no mostramos metadata técnica, sino explicaciones entendibles.
    private var privacyFindingsList: some View {
        VStack(alignment: .leading, spacing: 14) {
            
            Text("Hallazgos de privacidad")
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            
            ForEach(privacyFindings) { finding in
                HStack(alignment: .top, spacing: 14) {
                    
                    // Ícono del hallazgo
                    Image(systemName: finding.iconName)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(finding.riskLevel.color)
                        .frame(width: 30)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        
                        // Título del hallazgo
                        Text(finding.title)
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        
                        // Explicación del riesgo
                        Text(finding.description)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))
                            .lineSpacing(3)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(finding.riskLevel.color.opacity(0.35), lineWidth: 1)
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


#Preview {
    ContentView()
}
