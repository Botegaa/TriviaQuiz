//
//  Question.swift
//  DynamoxQuiz
//
//  Created by Pedro Botega on 30/07/25.
//

import Foundation

struct Question {
    let question: String
    let correctAnswer: String
    let incorrectAnswers: [String]

    var allAnswers: [String] {
        (incorrectAnswers + [correctAnswer]).shuffled()
    }
}
