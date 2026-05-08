import Foundation
import RxSwift

class QuizViewModel {

    private let service = APIService()
    private let disposeBag = DisposeBag()

    var currentQuestion: Question?

    let question = PublishSubject<Question>()
    let options = PublishSubject<[String]>()
    let answerResult = PublishSubject<Bool>()
    let quizFinished = PublishSubject<Void>()

    var questionCount = 0
    let maxQuestions = 10

    var correctCount = 0
    var wrongCount = 0

    func loadQuestion() {

        if questionCount >= maxQuestions {
            quizFinished.onNext(())
            return
        }

        print("🔵 Carregando pergunta...")

        service.fetchQuestion()
            .observe(on: MainScheduler.instance)
            .subscribe(onSuccess: { [weak self] question in
                guard let self = self else { return }

                print("✅ Pergunta recebida:", question.question)

                self.currentQuestion = question
                self.questionCount += 1

                self.question.onNext(question)
                self.options.onNext(question.allAnswers)

            }, onFailure: { error in
                print("❌ Erro ao carregar pergunta:", error.localizedDescription)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self.loadQuestion()
                }
            })
            .disposed(by: disposeBag)
    }
    func submitAnswer(selectedAnswer: String) {
        guard let currentQuestion = currentQuestion else { return }

        let isCorrect = selectedAnswer == currentQuestion.correctAnswer

        if isCorrect {
            correctCount += 1
        } else {
            wrongCount += 1
        }

        answerResult.onNext(isCorrect)
    }
}
