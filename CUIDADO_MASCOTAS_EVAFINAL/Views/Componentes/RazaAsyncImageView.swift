//
//  RazaAsyncImageView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Miniatura/ícono de una mascota: trae en vivo una foto referencial de su raza
//  desde Dog CEO API. La primera vez que resuelve la URL la guarda en
//  `mascota.fotoURL` (Core Data) para no volver a golpear la API en cada
//  aparición de la fila.
//

import SwiftUI

struct RazaAsyncImageView: View {
    @ObservedObject var mascota: Mascota

    @State private var urlImagen: URL?
    @State private var cargando = false

    var body: some View {
        Group {
            if let urlImagen {
                AsyncImage(url: urlImagen) { fase in
                    switch fase {
                    case .success(let imagen):
                        imagen.resizable().scaledToFill()
                    default:
                        marcadorDePosicion
                    }
                }
            } else {
                marcadorDePosicion
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .task {
            await cargarImagenSiHaceFalta()
        }
    }

    private var marcadorDePosicion: some View {
        ZStack {
            Color(.systemGray5)
            if cargando {
                ProgressView()
            } else {
                Image(systemName: "pawprint.fill")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func cargarImagenSiHaceFalta() async {
        if let guardada = mascota.fotoURL, let url = URL(string: guardada) {
            urlImagen = url
            return
        }
        cargando = true
        defer { cargando = false }
        if let url = try? await BreedService.shared.obtenerImagen(claveAPI: mascota.razaClaveAPI, nombreRaza: mascota.raza) {
            urlImagen = url
            mascota.fotoURL = url.absoluteString
            try? mascota.managedObjectContext?.save()
        }
    }
}
