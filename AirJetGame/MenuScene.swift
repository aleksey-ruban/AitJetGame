//
//  MenuScene.swift
//  AirJetGame
//
//  Created by Aleksey Ruban on 23.12.2025.
//

import SpriteKit

class MenuScene: SKScene {

    override func didMove(to view: SKView) {
        setupBackground()
        addClouds()
        addPlane()
        addLabels()
    }

    private func setupBackground() {
        // Light sky blue: RGB (135, 206, 250)
        backgroundColor = SKColor(
            red: 135.0/255.0,
            green: 206.0/255.0,
            blue: 250.0/255.0,
            alpha: 1.0
        )
    }

    // Облака как спрайты
    private func addClouds() {
        for i in 0..<3 {
            let cloud = SKSpriteNode(imageNamed: "cloud")
            cloud.setScale(0.14)
            cloud.position = CGPoint(
                x: frame.width * CGFloat(i + 1) / 4,
                y: frame.height - 140
            )
            cloud.zPosition = -5
            addChild(cloud)
        }
    }

    // Самолёт по центру
    private func addPlane() {
        let plane = SKSpriteNode(imageNamed: "plane")
        plane.setScale(0.1)
        plane.position = CGPoint(x: frame.midX, y: frame.midY + 40)
        plane.zPosition = 1
        addChild(plane)
    }

    // Текст: русский, жирный, белый
    private func addLabels() {
        let highScore = UserDefaults.standard.integer(forKey: "highScore")

        // Заголовок
        let titleLabel = SKLabelNode(fontNamed: "Avenir-Heavy")
        titleLabel.text = "AirJet"
        titleLabel.fontSize = 40
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: frame.midX, y: frame.midY + 150)
        titleLabel.zPosition = 2
        addChild(titleLabel)

        // Рекорд
        let bestLabel = SKLabelNode(fontNamed: "Avenir-Heavy")
        bestLabel.text = "Рекорд: \(highScore)"
        bestLabel.fontSize = 26
        bestLabel.fontColor = .white
        bestLabel.position = CGPoint(x: frame.midX, y: frame.midY - 40)
        bestLabel.zPosition = 2
        addChild(bestLabel)

        // Кнопка СТАРТ
        let startLabel = SKLabelNode(fontNamed: "Avenir-Heavy")
        startLabel.text = "СТАРТ"
        startLabel.fontSize = 34
        startLabel.fontColor = .white
        startLabel.position = CGPoint(x: frame.midX, y: frame.midY - 220)
        startLabel.name = "startButton"
        startLabel.zPosition = 2
        addChild(startLabel)
    }

    // Обработка нажатия по "СТАРТ"
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodesAtPoint = nodes(at: location)

        if nodesAtPoint.contains(where: { $0.name == "startButton" }) {
            let gameScene = GameScene(size: size)
            gameScene.scaleMode = .aspectFill
            view?.presentScene(gameScene, transition: .fade(withDuration: 0.3))
        }
    }
}
