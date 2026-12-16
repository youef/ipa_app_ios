import SwiftUI
import SceneKit
import UIKit

@main
struct YousefAdventureApp: App {
    var body: some Scene {
        WindowGroup {
            AdventureHomeView()
                .preferredColorScheme(.dark)
        }
    }
}

struct AdventureHomeView: View {
    @State private var game = AdventureGame()
    @State private var lane = 0
    @State private var score = 0
    @State private var collected: Set<Int> = []
    @State private var started = false

    private let lanes: [Float] = [-1.35, 0, 1.35]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.04, green: 0.12, blue: 0.22), Color(red: 0.02, green: 0.04, blue: 0.10)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("مغامرات يوسف").font(.system(size: 25, weight: .black, design: .rounded))
                        Text("اجمع العملات وتجنب العقبات").font(.system(size: 12)).foregroundStyle(.white.opacity(0.65))
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("النقاط").font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.6))
                        Text("\(score)").font(.system(size: 23, weight: .heavy, design: .rounded)).foregroundStyle(.yellow)
                    }.padding(.horizontal, 17).padding(.vertical, 9).background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
                }.padding(.horizontal, 20).padding(.top, 12)

                ZStack {
                    SceneKitGameView(scene: game.scene)
                        .clipShape(RoundedRectangle(cornerRadius: 28))
                        .overlay(RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.12), lineWidth: 1))
                    if !started {
                        VStack(spacing: 12) {
                            Text("🚀").font(.system(size: 48))
                            Text("جاهز للمغامرة؟").font(.system(size: 21, weight: .heavy))
                            Text("حرّك يوسف واجمع العملات الذهبية").font(.system(size: 12)).foregroundStyle(.white.opacity(0.75))
                            Button("ابدأ اللعب") { started = true }
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.black).padding(.horizontal, 28).padding(.vertical, 13)
                                .background(.yellow, in: Capsule())
                        }.padding(25).background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 24))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 14)

                HStack(spacing: 13) {
                    control("arrow.right", title: "يمين") { move(1) }
                    control("arrow.up", title: "قفز") { game.jump() }
                    control("arrow.left", title: "يسار") { move(-1) }
                }.padding(.horizontal, 20).padding(.bottom, 20)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func move(_ direction: Int) {
        guard started else { return }
        lane = min(2, max(0, lane + direction))
        game.move(to: lanes[lane])
        if !collected.contains(lane) {
            collected.insert(lane)
            score += 10
        }
    }

    private func control(_ icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Image(systemName: icon).font(.system(size: 22, weight: .black))
                Text(title).font(.system(size: 11, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity).frame(height: 70)
            .background(LinearGradient(colors: [Color.white.opacity(0.16), Color.white.opacity(0.07)], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 19))
            .overlay(RoundedRectangle(cornerRadius: 19).stroke(.white.opacity(0.12)))
        }.buttonStyle(.plain)
    }
}

@MainActor
final class AdventureGame: ObservableObject {
    let scene = SCNScene()

    init() {
        scene.background.contents = UIColor(red: 0.04, green: 0.18, blue: 0.29, alpha: 1)
        buildWorld()
    }

    private func buildWorld() {
        let camera = SCNCamera()
        camera.fieldOfView = 58
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 5.2, 10.5)
        cameraNode.eulerAngles = SCNVector3(-0.34, 0, 0)
        scene.rootNode.addChildNode(cameraNode)

        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.light?.intensity = 1100
        light.position = SCNVector3(-3, 8, 5)
        scene.rootNode.addChildNode(light)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 450
        scene.rootNode.addChildNode(fill)

        let ground = SCNFloor()
        ground.reflectivity = 0
        ground.firstMaterial?.diffuse.contents = UIColor(red: 0.12, green: 0.30, blue: 0.31, alpha: 1)
        let floorNode = SCNNode(geometry: ground)
        floorNode.position.y = -0.12
        scene.rootNode.addChildNode(floorNode)

        let road = SCNBox(width: 4.5, height: 0.12, length: 24, chamferRadius: 0.15)
        road.firstMaterial?.diffuse.contents = UIColor(red: 0.12, green: 0.15, blue: 0.22, alpha: 1)
        let roadNode = SCNNode(geometry: road)
        roadNode.position = SCNVector3(0, 0, -3)
        scene.rootNode.addChildNode(roadNode)

        for x: Float in [-0.72, 0.72] {
            let stripe = SCNBox(width: 0.035, height: 0.015, length: 22, chamferRadius: 0)
            stripe.firstMaterial?.diffuse.contents = UIColor.white.withAlphaComponent(0.35)
            let node = SCNNode(geometry: stripe)
            node.position = SCNVector3(x, 0.075, -3)
            scene.rootNode.addChildNode(node)
        }

        for z in stride(from: Float(5), through: Float(-15), by: Float(-3)) {
            for x: Float in [-3.1, 3.1] {
                let trunk = SCNCylinder(radius: 0.12, height: 1.1)
                trunk.firstMaterial?.diffuse.contents = UIColor(red: 0.35, green: 0.20, blue: 0.12, alpha: 1)
                let tree = SCNNode(geometry: trunk)
                tree.position = SCNVector3(x, 0.5, z)
                scene.rootNode.addChildNode(tree)
                let crown = SCNSphere(radius: 0.62)
                crown.firstMaterial?.diffuse.contents = UIColor(red: 0.16, green: 0.62, blue: 0.40, alpha: 1)
                let top = SCNNode(geometry: crown)
                top.position = SCNVector3(x, 1.35, z)
                scene.rootNode.addChildNode(top)
            }
        }

        addRobot()
        for (index, x) in [Float(-1.35), 0, 1.35].enumerated() {
            let coin = SCNCylinder(radius: 0.28, height: 0.09)
            coin.firstMaterial?.diffuse.contents = UIColor.systemYellow
            coin.firstMaterial?.metalness.contents = 0.8
            let node = SCNNode(geometry: coin)
            node.position = SCNVector3(x, 0.85, -2.4 - Float(index) * 1.4)
            node.eulerAngles.x = .pi / 2
            node.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 1.8)))
            scene.rootNode.addChildNode(node)
        }

        let rock = SCNBox(width: 0.72, height: 0.8, length: 0.65, chamferRadius: 0.12)
        rock.firstMaterial?.diffuse.contents = UIColor.systemOrange
        let obstacle = SCNNode(geometry: rock)
        obstacle.position = SCNVector3(0, 0.42, -7)
        scene.rootNode.addChildNode(obstacle)
    }

    private func addRobot() {
        let player = SCNNode()
        player.name = "yousef-player"
        player.position = SCNVector3(0, 0.1, 2.2)

        let body = SCNBox(width: 0.72, height: 0.88, length: 0.48, chamferRadius: 0.18)
        body.firstMaterial?.diffuse.contents = UIColor(red: 0.12, green: 0.72, blue: 0.85, alpha: 1)
        let torso = SCNNode(geometry: body)
        torso.position.y = 0.85
        player.addChildNode(torso)

        let head = SCNSphere(radius: 0.43)
        head.firstMaterial?.diffuse.contents = UIColor(red: 0.95, green: 0.76, blue: 0.55, alpha: 1)
        let face = SCNNode(geometry: head)
        face.position.y = 1.55
        player.addChildNode(face)

        for x: Float in [-0.15, 0.15] {
            let eye = SCNSphere(radius: 0.045)
            eye.firstMaterial?.diffuse.contents = UIColor.black
            let eyeNode = SCNNode(geometry: eye)
            eyeNode.position = SCNVector3(x, 1.6, 0.39)
            player.addChildNode(eyeNode)
        }

        let cap = SCNSphere(radius: 0.45)
        cap.firstMaterial?.diffuse.contents = UIColor.systemIndigo
        let hat = SCNNode(geometry: cap)
        hat.scale = SCNVector3(1, 0.42, 1)
        hat.position.y = 1.88
        player.addChildNode(hat)

        for x: Float in [-0.48, 0.48] {
            let arm = SCNCapsule(capRadius: 0.11, height: 0.62)
            arm.firstMaterial?.diffuse.contents = UIColor.systemCyan
            let node = SCNNode(geometry: arm)
            node.position = SCNVector3(x, 0.88, 0)
            node.eulerAngles.z = x < 0 ? -0.25 : 0.25
            player.addChildNode(node)
        }

        player.runAction(.repeatForever(.sequence([
            .moveBy(x: 0, y: 0.07, z: 0, duration: 0.45),
            .moveBy(x: 0, y: -0.07, z: 0, duration: 0.45)
        ])))
        scene.rootNode.addChildNode(player)
    }

    func move(to x: Float) {
        guard let player = scene.rootNode.childNode(withName: "yousef-player", recursively: true) else { return }
        player.runAction(.move(to: SCNVector3(x, player.position.y, player.position.z), duration: 0.18))
    }

    func jump() {
        guard let player = scene.rootNode.childNode(withName: "yousef-player", recursively: true) else { return }
        player.removeAction(forKey: "jump")
        let jump = SCNAction.sequence([
            .moveBy(x: 0, y: 1.15, z: 0, duration: 0.22),
            .moveBy(x: 0, y: -1.15, z: 0, duration: 0.25)
        ])
        player.runAction(jump, forKey: "jump")
    }
}

struct SceneKitGameView: UIViewRepresentable {
    let scene: SCNScene

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = scene
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        view.antialiasingMode = .multisampling4X
        view.isPlaying = true
        view.rendersContinuously = true
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        if uiView.scene !== scene { uiView.scene = scene }
    }
}
