import SwiftUI
import UIKit

@MainActor
@Observable
final class AnalysisViewModel {

    // MARK: - State machine
    enum State: Equatable {
        case idle
        case extractingText
        case analyzing
        case complete
        case failed(String)
    }

    // MARK: - Observed properties
    private(set) var state: State = .idle
    private(set) var analysis: ConversationAnalysis?
    private(set) var copiedTone: ReplyTone?

    // MARK: - Services
    private let visionService:  any TextExtracting
    private let aiCoachService: any ConversationAnalyzing

    init(
        visionService:  some TextExtracting      = VisionService(),
        aiCoachService: some ConversationAnalyzing = AICoachService()
    ) {
        self.visionService  = visionService
        self.aiCoachService = aiCoachService
    }

    /// The view model the app uses. DEBUG builds launched with
    /// `-ScreenshotFixture` get sample results instead of Vision and the model.
    static func live() -> AnalysisViewModel {
        #if DEBUG
        if ScreenshotFixture.screen != nil {
            return AnalysisViewModel(visionService: ScreenshotFixture.Vision(), aiCoachService: ScreenshotFixture.Coach())
        }
        #endif
        return AnalysisViewModel()
    }

    // MARK: - Analysis

    func analyze(image: UIImage, usageTracker: UsageTracker, isSubscribed: Bool = false) async {
        state = .extractingText

        do {
            let text    = try await visionService.extractText(from: image)
            state       = .analyzing
            let result  = try await aiCoachService.analyze(conversationText: text)
            analysis    = result
            // Only count against the free-tier limit for non-subscribers.
            if !isSubscribed { usageTracker.recordAnalysis() }
            state       = .complete
        } catch {
            // VisionError (and any type implementing LocalizedError.errorDescription)
            // already provides user-friendly copy — use it directly.
            // Raw LanguageModelSession errors contain internal Apple framework
            // identifiers that are confusing and untranslated for non-English users.
            let message: String
            if let localized = error as? LocalizedError,
               let desc = localized.errorDescription {
                message = desc
            } else {
                #if DEBUG
                message = error.localizedDescription
                #else
                message = String(localized: "Analysis failed. Please try again.")
                #endif
            }
            state = .failed(message)
        }
    }

    // MARK: - Private
    @ObservationIgnored
    private var copyFeedbackTask: Task<Void, Never>?

    // MARK: - Copy

    func copyReply(for tone: ReplyTone) {
        guard let text = analysis?.reply(for: tone) else { return }
        // 2-minute clipboard TTL: relationship messages shouldn't linger
        // silently after the user switches to another app.
        // "public.utf8-plain-text" is the canonical UTI for Swift String —
        // equivalent to what UIPasteboard.general.string = text writes internally.
        UIPasteboard.general.setItems(
            [["public.utf8-plain-text": text]],
            options: [.expirationDate: Date.now.addingTimeInterval(120), .localOnly: true]
        )
        copiedTone = tone
        AccessibilityNotification.Announcement(String(localized: "Copied")).post()

        copyFeedbackTask?.cancel()
        copyFeedbackTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            if copiedTone == tone {
                copiedTone = nil
            }
        }
    }

    /// Transitions to the failed state from outside the view model.
    /// Use when a caller encounters an error before `analyze(image:usageTracker:)`
    /// can be invoked — e.g. the Action Extension fails to load an image from
    /// NSExtensionContext before any Vision or AI work has started.
    func fail(with message: String) {
        state = .failed(message)
    }

    // MARK: - Reset

    func reset() {
        copyFeedbackTask?.cancel()
        copyFeedbackTask = nil
        state      = .idle
        analysis   = nil
        copiedTone = nil
    }
}

#if DEBUG
// MARK: - Store screenshot fixture (DEBUG builds only)

/// Sample results for App Store screenshots, so captures need neither a photo
/// nor the on-device model. Launch arguments:
/// `-ScreenshotFixture analysis|error|paywall|home` and `-FixtureSubscribed YES`.
/// The text follows the device language (en, de, es, fr, it, pt; else en).
enum ScreenshotFixture {
    static var screen: String? { UserDefaults.standard.string(forKey: "ScreenshotFixture") }
    static var isSubscribed: Bool { UserDefaults.standard.bool(forKey: "FixtureSubscribed") }

    struct Vision: TextExtracting {
        func extractText(from image: UIImage) async throws -> String {
            if ScreenshotFixture.screen == "error" { throw VisionService.VisionError.noTextFound }
            return ""
        }
    }

    struct Coach: ConversationAnalyzing {
        func analyze(conversationText: String) async throws -> ConversationAnalysis { ScreenshotFixture.analysis }
    }

    static var analysis: ConversationAnalysis {
        let language = String((Locale.preferredLanguages.first ?? "en").prefix(2))
        let t = samples[language] ?? samples["en"]!
        return ConversationAnalysis(
            emotionalSummary: t[0], calmReply: t[1], assertiveReply: t[2], vulnerableReply: t[3],
            humorousReply: t[4], dominantReply: t[5], submissiveReply: t[6], recommendedToneName: "Calm"
        )
    }

    /// summary, then Calm, Assertive, Heartfelt, Playful, Firm, Gentle.
    private static let samples: [String: [String]] = [
        "en": [
            "Your friend cancelled plans twice and apologized briefly. They seem stretched thin, not uninterested.",
            "No worries — sounds like a hectic week. Want to try again Saturday?",
            "Two cancellations in a row is hard for me. Can we pick a day and keep it?",
            "I was looking forward to seeing you. I'd love to find a time that really works for you.",
            "Third time's the charm? Saturday, and I'll even bring snacks.",
            "I'd like us to set a date we both commit to. Does Saturday work?",
            "No pressure at all. Whenever you're ready, I'd love to catch up."],
        "de": [
            "Dein Gegenüber hat zweimal abgesagt und sich kurz entschuldigt. Die Person wirkt überlastet, nicht desinteressiert.",
            "Kein Stress, klingt nach einer hektischen Woche. Wollen wir's am Samstag nochmal versuchen?",
            "Zweimal hintereinander abgesagt, das fällt mir schwer. Können wir einen Tag festlegen und uns daran halten?",
            "Ich hatte mich so aufs Wiedersehen gefreut. Ich würde gern einen Termin finden, der wirklich für dich passt.",
            "Aller guten Dinge sind drei? Samstag, und ich bringe sogar Snacks mit.",
            "Ich möchte, dass wir einen Termin vereinbaren, zu dem wir beide stehen. Passt Samstag?",
            "Kein Druck, wirklich. Melde dich einfach, wenn du so weit bist. Ich würde mich freuen, dich zu sehen."],
        "es": [
            "Tu amigo canceló los planes dos veces y se disculpó sin extenderse. Parece estar desbordado, no desinteresado.",
            "No pasa nada, se nota que fue una semana movida. ¿Probamos de nuevo el sábado?",
            "Dos cancelaciones seguidas me resultan difíciles. ¿Fijamos un día y lo respetamos?",
            "Tenía muchas ganas de verte. Me encantaría encontrar un momento que de verdad te venga bien.",
            "¿A la tercera va la vencida? Sábado, y hasta llevo algo para picar.",
            "Me gustaría que fijáramos una fecha a la que los dos nos comprometamos. ¿Te va bien el sábado?",
            "Sin presión, de verdad. Cuando te venga bien, me encantaría ponernos al día."],
        "fr": [
            "Votre ami a annulé deux fois et s'est excusé en deux mots. Il semble débordé, pas désintéressé.",
            "Pas de souci, ça a l'air d'être une semaine chargée. On retente samedi ?",
            "Deux annulations d'affilée, c'est dur pour moi. On fixe un jour et on s'y tient ?",
            "J'avais hâte de te voir. J'aimerais trouver un moment qui te convienne vraiment.",
            "Jamais deux sans trois ? Samedi, et j'apporte même de quoi grignoter.",
            "J'aimerais qu'on fixe une date à laquelle on s'engage tous les deux. Samedi, ça marche ?",
            "Aucune pression. Quand tu en auras envie, j'adorerais te retrouver."],
        "it": [
            "Il tuo amico ha annullato due volte i programmi e si è scusato brevemente. Sembra sommerso di impegni, non disinteressato.",
            "Nessun problema, sembra una settimana piena. Riproviamo sabato?",
            "Due annullamenti di fila per me sono pesanti. Fissiamo un giorno e rispettiamolo?",
            "Non vedevo l'ora di vederti. Mi piacerebbe trovare un momento che vada davvero bene a te.",
            "Alla terza è la volta buona? Sabato, e porto pure gli snack.",
            "Vorrei che fissassimo una data che rispettiamo entrambi. Sabato va bene?",
            "Nessuna pressione. Quando te la senti, mi farebbe piacere rivederci."],
        "pt": [
            "Seu amigo cancelou os planos duas vezes e pediu desculpas rapidinho. Parece estar sobrecarregado, não desinteressado.",
            "Sem problema — parece que a semana tá corrida. Quer tentar de novo no sábado?",
            "Dois cancelamentos seguidos pesam pra mim. Podemos escolher um dia e cumprir?",
            "Eu estava querendo muito te ver. Queria achar um horário que funcione de verdade pra você.",
            "À terceira é a certa? Sábado, e eu até levo uns petiscos.",
            "Quero que a gente marque uma data com a qual os dois se comprometam. Sábado funciona?",
            "Sem pressão nenhuma. Quando fizer sentido pra você, vou adorar colocar o papo em dia."],
    ]
}
#endif
