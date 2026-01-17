//
//  GameScene.swift
//  AirJetGame
//
//  Created by Aleksey Ruban on 23.12.2025.
//

import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {

    struct PhysicsCategory {
        static let plane: UInt32 = 0x1 << 0
        static let ground: UInt32 = 0x1 << 3
    }

    var plane: SKSpriteNode!
    var scoreLabel: SKLabelNode!
    var score = 0
    var isGameOver = false
    
    var obstacleGaps: [SKNode: [String: Any]] = [:]

    override func didMove(to view: SKView) {
        physicsWorld.gravity = CGVector(dx: 0, dy: -5.0)
        physicsWorld.contactDelegate = self

        // Такое же небо, как в меню
        backgroundColor = SKColor(
            red: 135.0/255.0,
            green: 206.0/255.0,
            blue: 250.0/255.0,
            alpha: 1.0
        )

        setupGround()
        addPlane()
        setupScoreLabel()
        startSpawningObstacles()
    }

    // Земля, чтобы не вылетал вниз экрана
    private func setupGround() {
        let ground = SKNode()
        ground.position = CGPoint(x: 0, y: 0)
        ground.physicsBody = SKPhysicsBody(edgeFrom: CGPoint(x: 0, y: 0),
                                           to: CGPoint(x: frame.width, y: 0))
        ground.physicsBody?.categoryBitMask = PhysicsCategory.ground
        ground.physicsBody?.contactTestBitMask = PhysicsCategory.plane
        ground.physicsBody?.collisionBitMask = PhysicsCategory.plane
        addChild(ground)
    }

    private func addPlane() {
        plane = SKSpriteNode(imageNamed: "plane")
        plane.setScale(0.1)
        plane.position = CGPoint(x: frame.width * 0.3, y: frame.midY)
        plane.zPosition = 1

        plane.physicsBody = SKPhysicsBody(texture: plane.texture!, size: plane.size)
        plane.physicsBody?.allowsRotation = false
        plane.physicsBody?.categoryBitMask = PhysicsCategory.plane
        plane.physicsBody?.contactTestBitMask = PhysicsCategory.ground
        plane.physicsBody?.collisionBitMask = PhysicsCategory.ground

        addChild(plane)
    }

    private func setupScoreLabel() {
        score = 0
        scoreLabel = SKLabelNode(fontNamed: "Avenir-Heavy")
        scoreLabel.fontSize = 32
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: frame.midX, y: frame.height - 120)
        scoreLabel.zPosition = 5
        scoreLabel.text = "Очки: 0"
        addChild(scoreLabel)
    }

    private func startSpawningObstacles() {
        let spawn = SKAction.run { [weak self] in
            self?.spawnObstaclePair()
        }
        let delay = SKAction.wait(forDuration: 3.0)
        let sequence = SKAction.sequence([spawn, delay])
        let repeatAction = SKAction.repeatForever(sequence)
        run(repeatAction, withKey: "spawnObstacles")
    }

    private func spawnObstaclePair() {
        let gapHeight = plane.size.height * 4
        let minY = frame.height * 0.25
        let maxY = frame.height * 0.75
        let randomY = CGFloat.random(in: minY...maxY)

        // Верхнее облако - БЕЗ ФИЗИКИ!
        let top = SKSpriteNode(imageNamed: "cloud")
        top.setScale(0.14)
        top.position = CGPoint(x: frame.width + top.size.width, y: randomY + gapHeight / 2 + top.size.height / 2)
        top.zPosition = 0
        top.name = "topCloud"
        addChild(top)

        // Нижнее облако - БЕЗ ФИЗИКИ!
        let bottom = SKSpriteNode(imageNamed: "cloud")
        bottom.setScale(0.14)
        bottom.position = CGPoint(x: frame.width + bottom.size.width, y: randomY - gapHeight / 2 - bottom.size.height / 2)
        bottom.zPosition = 0
        bottom.name = "bottomCloud"
        addChild(bottom)

        // Сохраняем gap данные
        let gapData: [String: Any] = ["y": randomY, "counted": false]
        obstacleGaps[top] = gapData

        // Плавное движение БЕЗ физики
        let distance = frame.width + top.size.width * 2
        let moveAction = SKAction.moveBy(x: -distance, y: 0, duration: 4.5)
        let removeAction = SKAction.removeFromParent()
        let sequence = SKAction.sequence([moveAction, removeAction])

        top.run(sequence)
        bottom.run(sequence)
    }

    // Тап: подбросить самолёт или, если игра окончена, вернуться в меню
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isGameOver {
            physicsWorld.speed = 1   // вернуть нормальную скорость
            let menu = MenuScene(size: size)
            menu.scaleMode = .aspectFill
            view?.presentScene(menu, transition: .fade(withDuration: 0.3))
            return
        }
        plane.physicsBody?.velocity = .zero
        plane.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 90))
    }

    // Контакты
    func didBegin(_ contact: SKPhysicsContact) {
        // Только земля вызывает gameOver
        let firstBody = contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask ? contact.bodyA : contact.bodyB
        let secondBody = contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask ? contact.bodyB : contact.bodyA
        
        if firstBody.categoryBitMask == PhysicsCategory.plane &&
           secondBody.categoryBitMask == PhysicsCategory.ground {
            gameOver()
        }
    }
    
    override func update(_ currentTime: TimeInterval) {
        checkGapPassages()
        checkCloudCollisions()
    }
    
    private func checkGapPassages() {
        for (obstacle, gapData) in obstacleGaps {
            guard let gapY = gapData["y"] as? CGFloat,
                  !(gapData["counted"] as? Bool ?? true) else { continue }
            
            // Центр gap'а относительно верхнего облака
            let gapCenterX = obstacle.position.x
            _ = gapCenterX - 30  // увеличена зона
            let gapRight = gapCenterX + 30
            
            // Самолет в зоне по X и Y (gapHeight учтено при создании)
            let gapHalfHeight: CGFloat = 75  // половина gapHeight/2
            if plane.position.x > gapRight &&
               plane.position.y > (gapY - gapHalfHeight) &&
               plane.position.y < (gapY + gapHalfHeight) {
                
                obstacleGaps[obstacle]?["counted"] = true
                score += 1
                scoreLabel.text = "Очки: \(score)"
                break
            }
        }
        
        // Очистка
        obstacleGaps = obstacleGaps.filter { node, _ in
            node.position.x > -frame.width * 2  // чуть дальше
        }
    }

    private func checkCloudCollisions() {
        guard !isGameOver else { return }

        // Прямоугольник самолёта (с учётом скейла)
        let planeRect = plane.calculateAccumulatedFrame()

        for node in children {
            guard node.name == "topCloud" || node.name == "bottomCloud" else { continue }
            guard let cloud = node as? SKSpriteNode else { continue }

            let cloudRect = cloud.calculateAccumulatedFrame()

            if planeRect.intersects(cloudRect) {
                gameOver()
                return
            }
        }
    }

    private func gameOver() {
        if isGameOver { return }
        isGameOver = true

        physicsWorld.speed = 0
        removeAction(forKey: "spawnObstacles")

        // Сохранить рекорд
        let highScore = UserDefaults.standard.integer(forKey: "highScore")
        if score > highScore {
            UserDefaults.standard.set(score, forKey: "highScore")
        }

        // Надпись "Проигрыш"
        let gameOverLabel = SKLabelNode(fontNamed: "Avenir-Heavy")
        gameOverLabel.text = "ПРОИГРЫШ"
        gameOverLabel.fontSize = 40
        gameOverLabel.fontColor = .white
        gameOverLabel.position = CGPoint(x: frame.midX, y: frame.midY + 20)
        gameOverLabel.zPosition = 10
        addChild(gameOverLabel)

        // Подсказка
        let hintLabel = SKLabelNode(fontNamed: "Avenir-Heavy")
        hintLabel.text = "Тап по экрану — в меню"
        hintLabel.fontSize = 24
        hintLabel.fontColor = .white
        hintLabel.position = CGPoint(x: frame.midX, y: frame.midY - 40)
        hintLabel.zPosition = 10
        addChild(hintLabel)
    }
}
