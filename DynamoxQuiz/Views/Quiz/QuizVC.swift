//import UIKit
import RxSwift

class QuizVC: UIViewController {

    let viewModel = QuizViewModel()
    let disposeBag = DisposeBag()

    private let quizScreen = QuizScreen()
    private var currentQuestion: Question?
    private var selectedAnswer: String?
    private let userName: String
    private var didAnswerCurrentQuestion = false

    init(userName: String) {
        self.userName = userName
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view = quizScreen
        navigationItem.hidesBackButton = true

        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        self.navigationController?.interactivePopGestureRecognizer?.delegate = nil

        setupBindings()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        quizScreen.showLoading()
        viewModel.loadQuestion()
    }

    private func setupBindings() {

        viewModel.question
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] question in
                guard let self = self else { return }


                self.quizScreen.hideLoading()

                self.didAnswerCurrentQuestion = false
                self.currentQuestion = question

                self.quizScreen.updateQuestion(with: question)

                self.quizScreen.updateQuestionCounter(
                    current: self.viewModel.questionCount,
                    total: self.viewModel.maxQuestions
                )
            })
            .disposed(by: disposeBag)

        viewModel.options
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] options in
                guard let self = self else { return }

                self.quizScreen.updateOptions(
                    with: options,
                    submitAction: { selected in
                        guard self.didAnswerCurrentQuestion == false else { return }

                        self.didAnswerCurrentQuestion = true
                        self.selectedAnswer = selected
                        self.viewModel.submitAnswer(selectedAnswer: selected)
                    }
                )
            })
            .disposed(by: disposeBag)

        viewModel.answerResult
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] isCorrect in
                guard let self = self,
                      let selected = self.selectedAnswer else { return }

                self.quizScreen.highlightButtons(
                    selectedAnswer: selected,
                    isCorrect: isCorrect
                )

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    self.selectedAnswer = nil
                    self.didAnswerCurrentQuestion = false
                    self.quizScreen.showLoading()
                    self.viewModel.loadQuestion()
                }
            })
            .disposed(by: disposeBag)

        viewModel.quizFinished
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in
                guard let self = self else { return }

                let resultVC = ResultVC(
                    correctAnswers: self.viewModel.correctCount,
                    wrongAnswers: self.viewModel.wrongCount,
                    userName: self.userName
                )

                self.navigationController?.pushViewController(resultVC, animated: true)
            })
            .disposed(by: disposeBag)
    }
}
