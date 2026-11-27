import Foundation
import FirebaseFirestore
import Combine

class FirestoreService: ObservableObject {
    @Published var songs: [Song] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private var db = Firestore.firestore()
    private var listenerRegistration: ListenerRegistration?

    init() {
        fetchSongs()
    }

    deinit {
        listenerRegistration?.remove()
    }

    func fetchSongs() {
        isLoading = true
        listenerRegistration = db.collection("songs")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false

                if let error = error {
                    self.errorMessage = error.localizedDescription
                    print("Error fetching songs: \(error.localizedDescription)")
                    return
                }

                guard let documents = snapshot?.documents else {
                    self.songs = []
                    return
                }

                self.songs = documents.compactMap { doc -> Song? in
                    var song = try? doc.data(as: Song.self)
                    if song != nil && song?.id == nil {
                        song?.id = doc.documentID
                    }
                    return song
                }
            }
    }
}
