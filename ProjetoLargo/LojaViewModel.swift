import SwiftUI

enum OrdemClassificacao: String, CaseIterable {
    case relevancia = "Relevância"
    case menorPreco = "Menor Preço"
    case maiorPreco = "Maior Preço"
    case nomeAZ     = "Nome A–Z"
}

@Observable
final class LojaViewModel {

    var produtos: [ProdutoArtesanal] = ProdutoArtesanal.exemplos

    var favoritos: [ProdutoArtesanal] {
        produtos.filter { $0.isFavorito }
    }

    var categorias: [String] {
        Array(Set(produtos.map { $0.categoria })).sorted()
    }

    func filtrar(busca: String, categoria: String?, ordem: OrdemClassificacao) -> [ProdutoArtesanal] {
        var lista = produtos

        if let cat = categoria {
            lista = lista.filter { $0.categoria == cat }
        }
        if !busca.isEmpty {
            lista = lista.filter {
                $0.nome.localizedCaseInsensitiveContains(busca) ||
                $0.categoria.localizedCaseInsensitiveContains(busca) ||
                $0.artesao.localizedCaseInsensitiveContains(busca)
            }
        }

        switch ordem {
        case .relevancia:  break
        case .menorPreco:  lista.sort { $0.preco < $1.preco }
        case .maiorPreco:  lista.sort { $0.preco > $1.preco }
        case .nomeAZ:      lista.sort { $0.nome < $1.nome }
        }

        return lista
    }

    func produtos(paraCategoria categoria: String) -> [ProdutoArtesanal] {
        produtos.filter { $0.categoria == categoria }
    }

    func toggleFavorito(_ id: UUID) {
        guard let idx = produtos.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
            produtos[idx].isFavorito.toggle()
        }
    }
}
