//
//  String+HTMLDecoded.swift
//  DynamoxQuiz
//
//  Created by Pedro Botega on 08/05/26.
//

import Foundation

extension String {
    func htmlDecoded() -> String {
        guard let data = self.data(using: .utf8) else { return self }

        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]

        if let decoded = try? NSAttributedString(data: data, options: options, documentAttributes: nil).string {
            return decoded
        }

        return self
    }
}
