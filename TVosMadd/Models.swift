//
//  Models.swift
//  TVosMadd
//
//  Created for The Living Room Library
//

import Foundation
import SwiftUI

// MARK: - Audiobook Model
struct Audiobook: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let author: String
    let coverUrl: String
    let summary: String
    let storyText: String // Expanded story text for scrolling display
    let durationMinutes: Int
    let genre: String
    let visualTheme: String
    let year: Int
    let rating: Double
}

// MARK: - User Profile Model
struct UserProfile: Identifiable, Hashable {
    let id: String
    let name: String
    let avatar: String
    
    // User-specific state
    var myLibrary: Set<String>
    var bookmarks: [String: [Int]]
    var continueListening: ContinueListening?
}

struct ContinueListening: Codable, Hashable {
    let bookId: String
    var progressInMinutes: Int
}

// MARK: - Playback State
class PlaybackState: ObservableObject {
    @Published var isPlaying: Bool = false
    @Published var currentBookId: String?
    @Published var progressInMinutes: Int = 0
    @Published var totalMinutes: Int = 0
    
    private var progressTimer: Timer?
    var audioManager = AudioPlaybackManager()
    
    func startPlayback(book: Audiobook, fromProgress: Int? = nil) {
        currentBookId = book.id
        totalMinutes = book.durationMinutes
        if let progress = fromProgress {
            progressInMinutes = progress
        }
        
        // Load and start audio
        audioManager.loadBook(book)
        if let progress = fromProgress {
            audioManager.seek(to: TimeInterval(progress * 60))
        }
        audioManager.play()
        isPlaying = true
        
        // Update progress timer
        progressTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlaying else { return }
            let currentSec = Int(self.audioManager.currentTime)
            self.progressInMinutes = currentSec / 60
            if self.progressInMinutes >= self.totalMinutes {
                self.pausePlayback()
            }
        }
    }
    
    func pausePlayback() {
        isPlaying = false
        audioManager.pause()
        progressTimer?.invalidate()
        progressTimer = nil
    }
    
    func resumePlayback() {
        guard currentBookId != nil else { return }
        audioManager.play()
        isPlaying = true
        
        progressTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlaying else { return }
            let currentSec = Int(self.audioManager.currentTime)
            self.progressInMinutes = currentSec / 60
            if self.progressInMinutes >= self.totalMinutes {
                self.pausePlayback()
            }
        }
    }
    
    func togglePlayPause(book: Audiobook, fromProgress: Int? = nil) {
        if currentBookId == book.id {
            if isPlaying {
                pausePlayback()
            } else {
                resumePlayback()
            }
        } else {
            startPlayback(book: book, fromProgress: fromProgress)
        }
    }
    
    func seekTo(minutes: Int) {
        progressInMinutes = min(max(0, minutes), totalMinutes)
    }
}

// MARK: - App State Manager
class AppState: ObservableObject {
    @Published var currentUser: UserProfile?
    @Published var allBooks: [Audiobook] = []
    @Published var playbackState = PlaybackState()
    @Published var navigationPath = NavigationPath()
    @Published var selectedBook: Audiobook?
    @Published var showPlayer = false
    
    init() {
        loadMockData()
        createDefaultProfiles()
    }
    
    private func createDefaultProfiles() {
        // Default profiles will be created when needed
    }
    
    func selectUser(_ user: UserProfile) {
        currentUser = user
        if let continueListening = user.continueListening,
           let book = allBooks.first(where: { $0.id == continueListening.bookId }) {
            playbackState.currentBookId = nil
            playbackState.progressInMinutes = continueListening.progressInMinutes
            playbackState.totalMinutes = book.durationMinutes
            playbackState.isPlaying = false
        }
    }
    
    func addToLibrary(bookId: String) {
        guard let user = currentUser else { return }
        var updatedLibrary = user.myLibrary
        updatedLibrary.insert(bookId)
        currentUser = UserProfile(
            id: user.id,
            name: user.name,
            avatar: user.avatar,
            myLibrary: updatedLibrary,
            bookmarks: user.bookmarks,
            continueListening: user.continueListening
        )
    }
    
    func removeFromLibrary(bookId: String) {
        guard let user = currentUser else { return }
        var updatedLibrary = user.myLibrary
        updatedLibrary.remove(bookId)
        currentUser = UserProfile(
            id: user.id,
            name: user.name,
            avatar: user.avatar,
            myLibrary: updatedLibrary,
            bookmarks: user.bookmarks,
            continueListening: user.continueListening
        )
    }
    
    func addBookmark(bookId: String, timestamp: Int) {
        guard let user = currentUser else { return }
        var updatedBookmarks = user.bookmarks
        if updatedBookmarks[bookId] == nil {
            updatedBookmarks[bookId] = []
        }
        updatedBookmarks[bookId]?.append(timestamp)
        currentUser = UserProfile(
            id: user.id,
            name: user.name,
            avatar: user.avatar,
            myLibrary: user.myLibrary,
            bookmarks: updatedBookmarks,
            continueListening: user.continueListening
        )
    }
    
    func updateContinueListening(bookId: String, progress: Int) {
        guard let user = currentUser else { return }
        currentUser = UserProfile(
            id: user.id,
            name: user.name,
            avatar: user.avatar,
            myLibrary: user.myLibrary,
            bookmarks: user.bookmarks,
            continueListening: ContinueListening(bookId: bookId, progressInMinutes: progress)
        )
    }
    
    func loadMockData() {
        allBooks = MockData.audiobooks
    }
    
    // Safe navigation path management
    func navigateBack() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }
    
    func navigateToHome() {
        // Create a new empty NavigationPath to reset navigation
        navigationPath = NavigationPath()
    }
}

// MARK: - Mock Data with High-Quality Sri Lankan Stories & Covers
struct MockData {
    static let audiobooks: [Audiobook] = [
        // Sri Lankan-inspired collection
        Audiobook(
            id: "1",
            title: "Colombo Nights",
            author: "Ishara Perera",
            coverUrl: "https://placehold.co/800x1200/111827/FFFFFF?text=Colombo%20Nights",
            summary: "A young architect returns to Colombo after years abroad and discovers a city pulsing with new life, old secrets and unfinished love.",
            storyText: """
            Rain glowed on Galle Road like a sheet of melted glass, catching every neon sign and trishaw light as they flickered in the humid night. Nadee stepped out of the taxi, suitcase in hand, and felt the familiar weight of Colombo air wrap around her — thick with sea salt, petrol, and the distant smell of frying isso wade.

            She had promised herself she would only stay a few weeks. Just long enough to help her parents with the old house in Borella and sort out the paperwork. But the city had other plans. Every corner carried a memory, every street a face she had tried to forget.

            As she walked past the tiny kovil at the junction, bells began to ring for evening pooja, mingling with the call to prayer that drifted from a mosque deeper in the lanes. Colombo was still the same patchwork of faiths, food, and gossip — but now glass towers rose behind the tiled roofs, and the skyline shimmered with cranes.

            When she saw him again, leaning against a trishaw outside the tea shop they used to skip class to visit, it felt as if the years had folded like a palm leaf fan. The city, the sea breeze, and the distant sound of drums from a nearby temple stitched them back into a story she thought was over — a story that began, and perhaps had to end, under the warm, restless lights of Colombo nights.
            """,
            durationMinutes: 620,
            genre: "Romance",
            visualTheme: "city",
            year: 2024,
            rating: 4.8
        ),
        Audiobook(
            id: "2",
            title: "Tea Fields of Ella",
            author: "Malith Fernando",
            coverUrl: "https://placehold.co/800x1200/0F172A/FFFFFF?text=Tea%20Fields%20of%20Ella",
            summary: "Amid the misty hills of Ella, a young tea plucker uncovers a family secret that could change the future of the entire estate.",
            storyText: """
            The first train whistle drifted through the valley just before dawn, a long, sleepy sigh that rolled over the tea fields like fog. Kavindi pulled her shawl tight and watched the mist unravel along the slopes, revealing endless rows of bright green leaves beaded with silver dew.

            Every morning of her life had begun here, between the neat bushes and the red-dusted paths where her grandmother's footsteps still seemed to echo. But this morning was different. Tomorrow, surveyors from Colombo would arrive with clipboards and sharp smiles, talking of \"development\" and \"opportunity\".

            As she climbed higher, the wind carried the smell of woodsmoke from the line-rooms, the sing-song of gossiping pickers, and the distant clatter of cups from the estate bungalow. The land felt alive — the way the tea bushes leaned into the slopes, the way streams threaded the hills with cold, clear water.

            Hidden among the trees near the old viewpoint, she found the weathered stone her grandmother once pointed out — a marker from another time, carved with symbols that were neither Sinhala nor Tamil. Beneath it, wrapped carefully in oilcloth, waited a bundle of letters and a map that suggested the estate was never meant to belong to a single company, but to the people who had coaxed life from these hills for generations.
            """,
            durationMinutes: 540,
            genre: "Drama",
            visualTheme: "forest",
            year: 2023,
            rating: 4.7
        ),
        Audiobook(
            id: "3",
            title: "Fort by the Sea",
            author: "Dilini Jayawardena",
            coverUrl: "https://placehold.co/800x1200/020617/FFFFFF?text=Fort%20by%20the%20Sea",
            summary: "Inside the ancient ramparts of Galle Fort, three generations of one family confront love, loss, and the rising tide.",
            storyText: """
            The sea crashed against the old Dutch walls with the same stubborn rhythm it had kept for centuries, sending spray up towards the promenade where tourists posed for photos as the sun melted into the horizon. For Maya, the Fort was not a postcard. It was a maze of stories that clung to every lime-washed wall and creaky wooden balcony.

            Her family had run the same tiny guesthouse on Lighthouse Street since her great-grandfather’s time. The rooms smelled of cinnamon, old books, and strong Ceylon tea. Each monsoon season brought leaks in the tiled roof and lizards in the corridors, but also returning guests who felt more like relatives than customers.

            When a boutique hotel chain offered to buy the property, promising infinity pools and rooftop bars, the offer split the family. Her father saw security; her grandmother saw erasure. Somewhere between their arguments and the whisper of the waves, Maya found an old journal hidden behind a loose brick — written by a young woman who had watched the first lighthouse being lit and dreamed of seeing the world beyond the ramparts.

            As the pages unfolded, Maya realized that the Fort was not just a relic to be preserved or a prize to be sold. It was a living harbor of memories, and its future would be shaped by the courage of those willing to listen to the tide.
            """,
            durationMinutes: 510,
            genre: "Family",
            visualTheme: "ocean",
            year: 2022,
            rating: 4.6
        ),
        Audiobook(
            id: "4",
            title: "Rain over Kandy Lake",
            author: "Sanjaya Ranasinghe",
            coverUrl: "https://placehold.co/800x1200/111827/FFFFFF?text=Kandy%20Lake",
            summary: "A historian in Kandy races to protect a fragile manuscript as political tensions, memories of war, and sudden rainstorms close in.",
            storyText: """
            The surface of Kandy Lake turned to hammered silver as the first drops of rain fell, blurring the reflection of the Temple of the Tooth into an impressionist painting. Dr. Nirmal Jayasekara watched from the veranda of the museum, one hand wrapped around a cup of milk tea gone cold.

            On his desk behind him lay a palm-leaf manuscript so delicate it seemed afraid of air. The ola leaves were etched with tight Sinhala script and adorned with faded drawings of kings, elephants, and processions by torchlight. If his hunch was right, this document could rewrite a chapter of island history — and expose truths some people would rather keep submerged.

            Outside, thunder rolled over the hills, echoing like old artillery. Kandy was a place where beauty and memory sat side by side, sharing the same glass of sweet tea. Schoolchildren fed fish at the lake’s edge, while older men in white sarongs debated politics under dripping eaves.

            As rumors spread of impending unrest, Nirmal had to decide whether to hide the manuscript, share it with the world, or entrust it to the guardians at the Temple. Each choice carried its own storm, and the rain over Kandy Lake showed no sign of stopping.
            """,
            durationMinutes: 580,
            genre: "Historical",
            visualTheme: "study",
            year: 2021,
            rating: 4.7
        ),
        Audiobook(
            id: "5",
            title: "Trains to Jaffna",
            author: "Tharushi Nadaraja",
            coverUrl: "https://placehold.co/800x1200/0B1120/FFFFFF?text=Trains%20to%20Jaffna",
            summary: "On a long train journey from Colombo to Jaffna, strangers share food, stories, and the quiet work of healing after conflict.",
            storyText: """
            The Yal Devi rattled northward, pulling away from the suburbs and into open fields where white egrets stepped like careful thoughts through the flooded paddy. In the second-class carriage, plastic fans spun lazily and the air smelled of ripe bananas, newspaper ink, and the faint spice of curry packets.

            An old man in a neatly pressed sarong offered roasted peanuts to a young software engineer who stared at his phone, pretending not to be moved by the Tamil love song playing from someone's tinny speaker. Across the aisle, a nun from Negombo taught a little boy how to fold an origami boat from his ticket stub.

            As the train crossed rivers and red earth, stories began to flow — of checkpoints and closures, of years when this journey could not be made at all, of letters that never arrived and cousins found again through Facebook. For some, this was a return after decades. For others, it was the first time their feet would touch the soil of Jaffna.

            By the time the train rolled past palmyrah trees and glimpses of the northern sea, the carriage felt like a small moving country in itself. The journey did not erase the past, but it stitched together a fragile, hopeful track between people who had once been taught to fear one another.
            """,
            durationMinutes: 600,
            genre: "Literary",
            visualTheme: "city",
            year: 2020,
            rating: 4.9
        ),
        Audiobook(
            id: "6",
            title: "Waves of Mirissa",
            author: "Chathurika Silva",
            coverUrl: "https://placehold.co/800x1200/020617/FFFFFF?text=Waves%20of%20Mirissa",
            summary: "A surfer, a marine biologist, and a village fisherman fight to protect whales and a fading coastline in Mirissa.",
            storyText: """
            At dawn, the sea off Mirissa was glass, tinted pink and gold by a shy sun peeking over the horizon. Lihini paddled her board past the gentle break, her arms slicing through water that still remembered the night’s coolness. Out here, away from beach bars and Instagram poses, the ocean felt ancient and alert.

            Her father’s fishing boat bobbed nearby, paint peeling but flag flying. He had never understood why she preferred surf wax and tide charts to the steady rhythm of cast nets and diesel engines. Yet when the whales began to change their routes and plastic washed ashore in tangled bouquets, their two worlds collided.

            Together with Ravi, a soft-spoken marine biologist who carried waterproof notebooks and quiet anger, they started to document what was happening: the propeller scars on whale backs, the reefs smothered in ghost nets, the turtles caught in six-pack rings. Tour operators wanted more boats, louder engines, faster trips. The whales wanted silence.

            As the southwest monsoon winds gathered strength, the trio realized that defending the ocean meant more than petitions and polite meetings. It meant teaching tourists to listen to whale songs, convincing fishermen that a healthy sea meant fuller nets, and learning to surf the strongest waves of all — the ones made of money and politics.
            """,
            durationMinutes: 520,
            genre: "Environmental",
            visualTheme: "ocean",
            year: 2022,
            rating: 4.8
        ),
        Audiobook(
            id: "7",
            title: "Lanterns of Vesak",
            author: "Nadeesha Gunatilleke",
            coverUrl: "https://placehold.co/800x1200/111827/FFFFFF?text=Lanterns%20of%20Vesak",
            summary: "During Vesak in Colombo, a delivery rider weaves through streets of light while quietly searching for forgiveness.",
            storyText: """
            The city transformed overnight. One evening, the streets were ordinary — dusty pavements, tired billboards, a handful of flickering tube lights. The next, Colombo glowed like a stitched-together constellation. Vesak lanterns swung from every balcony and shopfront, their paper sides painted with lotus flowers, doves, and stories from the Jataka tales.

            Arjuna revved his motorbike at the traffic light near Town Hall, the delivery app on his phone buzzing like a trapped mosquito. He had taken extra shifts for Vesak, knowing the orders would pile up as families lit lamps and settled down to eat. The more trips he made, the less space there was for thinking about the accident on Baseline Road three months ago.

            As he wove through streets bathed in soft, colored light, he passed dansalas where strangers offered free rice and curry, ice cream, and steaming cups of coffee to anyone who stopped. Once, a little girl pressed a candle into his hand and said, \"For the person you miss the most.\" He nearly dropped it.

            That night, when he finally parked the bike and walked alone to Beira Lake, the reflection of hundreds of lanterns trembled on the water. In their glow, he found the courage to call the number he had been avoiding, to say the words he had rehearsed a hundred times, and to let the city’s gentle light show him that forgiveness, like Vesak, came once a year but stayed much longer in the heart.
            """,
            durationMinutes: 480,
            genre: "Contemporary",
            visualTheme: "fireplace",
            year: 2019,
            rating: 4.5
        ),
        Audiobook(
            id: "8",
            title: "House by the Paddy Fields",
            author: "Ruwani Abeysekara",
            coverUrl: "https://placehold.co/800x1200/020617/FFFFFF?text=Paddy%20Fields",
            summary: "In a quiet village in Kurunegala, a family house becomes the center of a dispute that reveals the invisible labour of women.",
            storyText: """
            The house sat on the edge of the paddy fields, its blue walls fading under the sun like old fabric. Every New Year, cousins arrived from Colombo with boxes of sweets and stories about promotions, traffic, and air conditioning. But when the fireworks faded and the kiri bath was finished, they always left the washing up to Ammi and Aachchi.

            When Aachchi passed away, the will she left behind surprised everyone. The land, it said, belonged in equal share to her three granddaughters — not her sons. What seemed at first like a blessing quickly turned into an argument, with uncles quoting tradition and neighbors shaking their heads at the audacity of it.

            Tharika, who worked as a nurse in town, suddenly found herself at the center of a battle she had not asked for. She loved the house with its squeaky ceiling fan and jackfruit tree more than she loved the idea of owning it. But as she listened to stories of how her grandmother had quietly paid school fees, patched roofs, and covered debts without ever having her name on a deed, something inside her shifted.

            Under monsoon skies that turned the paddy fields into mirrors, the cousins met to decide what to do. The choice they made would determine not only the future of the house by the paddy fields, but also what kind of women they would become in a world still learning to value their work.
            """,
            durationMinutes: 560,
            genre: "Family",
            visualTheme: "forest",
            year: 2020,
            rating: 4.7
        ),
        Audiobook(
            id: "9",
            title: "Voices of Pettah",
            author: "Hashan Liyanage",
            coverUrl: "https://placehold.co/800x1200/0F172A/FFFFFF?text=Voices%20of%20Pettah",
            summary: "In the crowded streets of Pettah market, a stall owner records the stories of customers from every corner of the island.",
            storyText: """
            The morning rush in Pettah sounded like a hundred radios playing at once. Hawkers shouted prices over the honk of lorries and the squeal of handcarts, while vendors argued cheerfully about cricket scores. The smell of cardamom, dried fish, sweat, and fresh fabric braided together into a scent that could belong nowhere else.

            Azmath’s little electronics stall was wedged between a spice shop and a place that sold nothing but plastic flowers. He had learned long ago that the best way to survive the chaos was to listen. People told stories when they bargained, when they complained about power cuts, when they waited for change.

            One day, on a whim, he placed a small voice recorder next to the pile of batteries and earphones. \"Tell me a story while you wait,\" the handwritten sign said. At first, people laughed. Then a schoolgirl from Ratnapura leaned in to talk about her dream of becoming a pilot. A grandmother from Mannar shared a recipe that had survived displacement and dust storms. A bus conductor from Matara spoke about the day the sea came too far inland.

            As the memory card filled up, Azmath realized he was collecting something priceless — a patchwork portrait of Sri Lanka in its own words. The question was what to do with it, and whether the voices of Pettah were ready to be heard beyond the market streets.
            """,
            durationMinutes: 530,
            genre: "Anthology",
            visualTheme: "city",
            year: 2023,
            rating: 4.9
        ),
        Audiobook(
            id: "10",
            title: "Under the Jaffna Sky",
            author: "Anjala Sivarajah",
            coverUrl: "https://placehold.co/800x1200/020617/FFFFFF?text=Jaffna%20Sky",
            summary: "Returning to Jaffna after years abroad, a photographer confronts the ghosts of war and the tenderness of what remains.",
            storyText: """
            The Jaffna sky was bigger than she remembered. It stretched wide and pale over palmyrah trees, over red-sand roads and half-rebuilt houses, over shrines painted in bright blues and pinks. Anjali stepped off the bus with her camera bag digging into her shoulder and a knot in her throat she refused to name.

            She had left as a child when the checkpoints were high and the curfews long. In Toronto, Jaffna existed only in stories told over plates of string hoppers and in faded photographs taped to the fridge. Now, years later, she was back on assignment to document \"post-war recovery\" for an international magazine that liked before-and-after pictures.

            But the lens could not capture everything: the way neighbors paused mid-conversation when a helicopter passed overhead, the way elders counted absent faces during temple festivals, the way children played cricket in empty lots where houses once stood. Every frame she took felt incomplete.

            When she met Kavin, a teacher who ran a small photography club for local kids, he handed her a cheap plastic camera and said, \"Let them show you their Jaffna.\" Through their eyes, she began to see not just ruins and headlines, but mango trees heavy with fruit, bicycles racing the wind, and laughter that rose stubbornly, beautifully, under the vast Jaffna sky.
            """,
            durationMinutes: 610,
            genre: "Literary",
            visualTheme: "library",
            year: 2024,
            rating: 4.8
        )
    ]
    
    static let defaultProfiles: [UserProfile] = [
        UserProfile(
            id: "alex",
            name: "Alex",
            avatar: "person.circle.fill",
            myLibrary: ["1", "5", "9", "13", "17"],
            bookmarks: ["1": [120, 450], "5": [300]],
            continueListening: ContinueListening(bookId: "1", progressInMinutes: 125)
        ),
        UserProfile(
            id: "jordan",
            name: "Jordan",
            avatar: "person.circle.fill",
            myLibrary: ["3", "7", "11", "15", "19"],
            bookmarks: ["3": [200], "7": [150, 400]],
            continueListening: ContinueListening(bookId: "3", progressInMinutes: 205)
        ),
        UserProfile(
            id: "family",
            name: "Family",
            avatar: "person.3.fill",
            myLibrary: ["2", "4", "6", "8", "12", "16"],
            bookmarks: ["2": [100], "4": [250]],
            continueListening: ContinueListening(bookId: "2", progressInMinutes: 105)
        ),
        UserProfile(
            id: "sam",
            name: "Sam",
            avatar: "person.circle.fill",
            myLibrary: ["10", "14", "18"],
            bookmarks: ["10": [180]],
            continueListening: nil
        )
    ]
}
