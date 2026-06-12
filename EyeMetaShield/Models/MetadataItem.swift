//
//  MetadataItem.swift
//  EyeMetaShield
//
//  Created by Jefferson Guzman on 11/06/26.
//


// Este modelo representa un metadato individual encontrado en una imagen.
// Ejemplo:
// key: "{Exif}.DateTimeOriginal"
// value: "2026:06:11 19:30:22"
import Foundation

struct MetadataItem: Identifiable{
    let id = UUID() //Id unico para tomar la data y escribir las listas
    let key: String // Toma nombre/variable del dato o metadata
    let value: String // Toma el valor del metadato
}
