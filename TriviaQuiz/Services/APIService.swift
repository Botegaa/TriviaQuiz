import Foundation
import RxSwift

class APIService {

    private let baseURL = "https://opentdb.com/api.php"

    func fetchQuestion() -> Single<Question> {

        return Single.create { single in

            let urlString = "\(self.baseURL)?amount=1&type=multiple"

            guard let url = URL(string: urlString) else {
                single(.failure(NSError(domain: "URL inválida", code: 0)))
                return Disposables.create()
            }

            let task = URLSession.shared.dataTask(with: url) { data, response, error in

                if let error = error {
                    single(.failure(error))
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse else {
                    single(.failure(NSError(domain: "Resposta inválida", code: 0)))
                    return
                }

                guard (200...299).contains(httpResponse.statusCode) else {
                    single(.failure(NSError(domain: "Erro HTTP \(httpResponse.statusCode)", code: 0)))
                    return
                }

                guard let data = data else {
                    single(.failure(NSError(domain: "Sem dados", code: 0)))
                    return
                }

                do {
                    let decoded = try JSONDecoder().decode(TriviaResponse.self, from: data)
                    
                    if decoded.responseCode != 0 {
                        single(.failure(NSError(domain: "API sem perguntas disponíveis (response_code: \(decoded.responseCode))", code: 0)))
                        return
                    }

                    guard let trivia = decoded.results.first else {
                        single(.failure(NSError(domain: "Sem pergunta retornada", code: 0)))
                        return
                    }

                    let question = Question(
                        question: trivia.question.htmlDecoded(),
                        correctAnswer: trivia.correctAnswer.htmlDecoded(),
                        incorrectAnswers: trivia.incorrectAnswers.map { $0.htmlDecoded() }
                    )

                    single(.success(question))

                } catch {
                    single(.failure(error))
                }
            }

            task.resume()
            return Disposables.create { task.cancel() }
        }
    }
}
