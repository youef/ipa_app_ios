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
    @State private var started = false
    @State private var score = 0
    @State private var joystick = CGSize.zero

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(colors: [Color(red: 0.035, green: 0.10, blue: 0.16), Color(red: 0.02, green: 0.035, blue: 0.07)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                VStack(spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("مغامرات يوسف").font(.system(size: 24, weight: .black, design: .rounded))
                            Text("استكشف الحي • تحرك بحرية").font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.65))
                        }
                        Spacer()
                        VStack(spacing: 1) {
                            Text("العملات").font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.6))
                            Text("\(score)").font(.system(size: 22, weight: .heavy, design: .rounded)).foregroundStyle(.yellow)
                        }.padding(.horizontal, 15).padding(.vertical, 7).background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 15))
                    }.padding(.horizontal, 18).padding(.top, 8)

                    ZStack {
                        SceneKitGameView(scene: game.scene)
                            .clipShape(RoundedRectangle(cornerRadius: 25))
                            .overlay(RoundedRectangle(cornerRadius: 25).stroke(.white.opacity(0.13), lineWidth: 1))
                        VStack {
                            HStack {
                                Label("الحي الصغير", systemImage: "house.fill")
                                    .font(.system(size: 11, weight: .bold))
                                    .padding(.horizontal, 11).padding(.vertical, 8)
                                    .background(.black.opacity(0.42), in: Capsule())
                                Spacer()
                                Button {
                                    game.reset()
                                    score = 0
                                } label: {
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.system(size: 13, weight: .bold))
                                        .padding(10).background(.black.opacity(0.42), in: Circle())
                                }
                            }
                            Spacer()
                            if !started {
                                VStack(spacing: 10) {
                                    Text("🏡").font(.system(size: 43))
                                    Text("أهلاً بك في حي يوسف").font(.system(size: 20, weight: .heavy))
                                    Text("تجوّل بين البيوت واكتشف المكان").font(.system(size: 12)).foregroundStyle(.white.opacity(0.72))
                                    Button("ابدأ الاستكشاف") { started = true }
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(.black).padding(.horizontal, 24).padding(.vertical, 12)
                                        .background(.yellow, in: Capsule())
                                }.padding(22).background(.black.opacity(0.66), in: RoundedRectangle(cornerRadius: 23))
                            }
                            Spacer()
                            HStack {
                                Text("اسحب عصا التحكم للمشي")
                                    .font(.system(size: 10, weight: .semibold))
                                    .padding(.horizontal, 10).padding(.vertical, 7)
                                    .background(.black.opacity(0.42), in: Capsule())
                                Spacer()
                                Text("3D")
                                    .font(.system(size: 10, weight: .black))
                                    .padding(.horizontal, 10).padding(.vertical, 7)
                                    .background(.black.opacity(0.42), in: Capsule())
                            }
                        }.padding(13)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 12)

                    HStack(spacing: 18) {
                        joystickPad
                        Spacer(minLength: 4)
                        Button {
                            guard started else { return }
                            game.jump()
                        } label: {
                            VStack(spacing: 5) {
                                Image(systemName: "arrow.up").font(.system(size: 25, weight: .black))
                                Text("قفز").font(.system(size: 11, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .frame(width: 76, height: 76)
                            .background(LinearGradient(colors: [.orange, .red.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 2))
                            .shadow(color: .orange.opacity(0.25), radius: 12, y: 5)
                        }.buttonStyle(.plain)
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, max(geometry.safeAreaInsets.bottom == 0 ? 12 : 5, 5))
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private var joystickPad: some View {
        ZStack {
            Circle().fill(.white.opacity(0.08)).frame(width: 116, height: 116)
                .overlay(Circle().stroke(.white.opacity(0.18), lineWidth: 2))
            Circle().fill(.white.opacity(0.10)).frame(width: 76, height: 76)
            Circle().fill(LinearGradient(colors: [Color(red: 0.30, green: 0.75, blue: 0.95), Color(red: 0.10, green: 0.38, blue: 0.72)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 48, height: 48)
                .overlay(Circle().stroke(.white.opacity(0.55), lineWidth: 1.5))
                .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
                .offset(joystick)
        }
        .frame(width: 116, height: 116)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    guard started else { return }
                    let dx = max(-34, min(34, value.translation.width))
                    let dy = max(-34, min(34, value.translation.height))
                    joystick = CGSize(width: dx, height: dy)
                    game.walk(horizontal: Float(dx / 34), forward: Float(-dy / 34))
                }
                .onEnded { _ in
                    joystick = .zero
                    game.stopWalking()
                }
        )
    }
}

@MainActor
final class AdventureGame: ObservableObject {
    let scene = SCNScene()
    private let player = SCNNode()
    private let cameraNode = SCNNode()
    private var lastMove = Date.distantPast
    private var isJumping = false

    init() {
        scene.background.contents = UIColor(red: 0.48, green: 0.73, blue: 0.88, alpha: 1)
        scene.fogColor = UIColor(red: 0.62, green: 0.78, blue: 0.79, alpha: 1)
        scene.fogStartDistance = 28
        scene.fogEndDistance = 75
        buildWorld()
    }

    private func material(_ color: UIColor, roughness: CGFloat = 0.85) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.roughness.contents = roughness
        return m
    }

    private func box(_ name: String, _ size: SCNVector3, _ position: SCNVector3, _ color: UIColor, chamfer: CGFloat = 0) -> SCNNode {
        let g = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: chamfer)
        g.materials = [material(color)]
        let n = SCNNode(geometry: g)
        n.name = name
        n.position = position
        scene.rootNode.addChildNode(n)
        return n
    }

    private func buildWorld() {
        let camera = SCNCamera()
        camera.fieldOfView = 62
        camera.zFar = 100
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 6.3, 9.5)
        cameraNode.constraints = [SCNLookAtConstraint(target: player)]
        scene.rootNode.addChildNode(cameraNode)

        let sun = SCNNode()
        sun.light = SCNLight()
        sun.light?.type = .directional
        sun.light?.intensity = 1150
        sun.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0)
        scene.rootNode.addChildNode(sun)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 380
        scene.rootNode.addChildNode(ambient)

        let ground = SCNFloor()
        ground.reflectivity = 0
        ground.firstMaterial = material(UIColor(red: 0.34, green: 0.55, blue: 0.36, alpha: 1))
        let grass = SCNNode(geometry: ground)
        grass.position.y = -0.08
        scene.rootNode.addChildNode(grass)

        // A walkable neighborhood with intersecting roads and sidewalks.
        box("main-road", SCNVector3(5.2, 0.10, 42), SCNVector3(0, 0, 0), UIColor(red: 0.22, green: 0.25, blue: 0.28, alpha: 1), chamfer: 0.04)
        box("cross-road", SCNVector3(42, 0.11, 5.2), SCNVector3(0, 0.01, -1), UIColor(red: 0.22, green: 0.25, blue: 0.28, alpha: 1), chamfer: 0.04)
        box("walk-left", SCNVector3(1.1, 0.13, 42), SCNVector3(-3.05, 0.02, 0), UIColor(red: 0.72, green: 0.68, blue: 0.57, alpha: 1))
        box("walk-right", SCNVector3(1.1, 0.13, 42), SCNVector3(3.05, 0.02, 0), UIColor(red: 0.72, green: 0.68, blue: 0.57, alpha: 1))
        box("walk-top", SCNVector3(42, 0.13, 1.1), SCNVector3(0, 0.02, -4.05), UIColor(red: 0.72, green: 0.68, blue: 0.57, alpha: 1))
        box("walk-bottom", SCNVector3(42, 0.13, 1.1), SCNVector3(0, 0.02, 2.05), UIColor(red: 0.72, green: 0.68, blue: 0.57, alpha: 1))

        for z in stride(from: Float(-18), through: Float(18), by: Float(3)) {
            box("road-dash", SCNVector3(0.10, 0.02, 1.35), SCNVector3(0, 0.07, z), UIColor.white.withAlphaComponent(0.82))
        }

        // Colorful low-poly houses on both sides of the streets.
        let houseColors: [UIColor] = [
            UIColor(red: 0.91, green: 0.70, blue: 0.48, alpha: 1),
            UIColor(red: 0.83, green: 0.84, blue: 0.73, alpha: 1),
            UIColor(red: 0.82, green: 0.58, blue: 0.49, alpha: 1),
            UIColor(red: 0.70, green: 0.78, blue: 0.75, alpha: 1)
        ]
        for i in 0..<5 {
            let z = Float(-16 + i * 7)
            makeHouse(x: -7.2, z: z, tint: houseColors[i % houseColors.count], rotation: 0)
            makeHouse(x: 7.2, z: z - 2, tint: houseColors[(i + 1) % houseColors.count], rotation: 0)
        }
        for i in 0..<3 {
            let x = Float(-15 + i * 7)
            makeHouse(x: x, z: -10, tint: houseColors[(i + 2) % houseColors.count], rotation: .pi / 2)
            makeHouse(x: x + 3, z: 10, tint: houseColors[i % houseColors.count], rotation: .pi / 2)
        }

        for z in stride(from: Float(-17), through: Float(17), by: Float(6)) {
            makeLamp(x: -3.8, z: z)
            makeLamp(x: 3.8, z: z + 2)
            makeTree(x: -5.0, z: z + 1)
            makeTree(x: 5.0, z: z - 1)
        }

        makeFountain()
        makeBench(x: -4.8, z: -2)
        makeBench(x: 4.8, z: -2)
        makePlayer()
        makeCoins()
        updateCamera()
    }

    private func makeHouse(x: Float, z: Float, tint: UIColor, rotation: Float) {
        let root = SCNNode()
        root.position = SCNVector3(x, 0, z)
        root.eulerAngles.y = rotation
        scene.rootNode.addChildNode(root)

        let wall = SCNBox(width: 3.2, height: 2.45, length: 2.8, chamferRadius: 0.06)
        wall.materials = [material(tint)]
        let walls = SCNNode(geometry: wall)
        walls.position.y = 1.25
        root.addChildNode(walls)

        let roofColor = UIColor(red: 0.43, green: 0.19, blue: 0.16, alpha: 1)
        let roofA = SCNBox(width: 1.85, height: 0.16, length: 3.2, chamferRadius: 0.03)
        roofA.materials = [material(roofColor)]
        let a = SCNNode(geometry: roofA)
        a.position = SCNVector3(-0.72, 2.58, 0)
        a.eulerAngles.z = -0.58
        root.addChildNode(a)
        let roofB = SCNBox(width: 1.85, height: 0.16, length: 3.2, chamferRadius: 0.03)
        roofB.materials = [material(roofColor)]
        let b = SCNNode(geometry: roofB)
        b.position = SCNVector3(0.72, 2.58, 0)
        b.eulerAngles.z = 0.58
        root.addChildNode(b)

        let door = SCNBox(width: 0.72, height: 1.35, length: 0.09, chamferRadius: 0.04)
        door.materials = [material(UIColor(red: 0.30, green: 0.18, blue: 0.12, alpha: 1))]
        let doorNode = SCNNode(geometry: door)
        doorNode.position = SCNVector3(0, 0.70, 1.445)
        root.addChildNode(doorNode)

        for wx: Float in [-1.0, 1.0] {
            let window = SCNBox(width: 0.62, height: 0.62, length: 0.08, chamferRadius: 0.03)
            window.materials = [material(UIColor(red: 0.38, green: 0.72, blue: 0.84, alpha: 1))]
            let wn = SCNNode(geometry: window)
            wn.position = SCNVector3(wx, 1.55, 1.45)
            root.addChildNode(wn)
            let frame = SCNBox(width: 0.70, height: 0.07, length: 0.10, chamferRadius: 0)
            frame.materials = [material(UIColor.white)]
            let sill = SCNNode(geometry: frame)
            sill.position = SCNVector3(wx, 1.55, 1.51)
            root.addChildNode(sill)
        }
        let step = SCNBox(width: 1.0, height: 0.16, length: 0.45, chamferRadius: 0.03)
        step.materials = [material(UIColor.lightGray)]
        let stepNode = SCNNode(geometry: step)
        stepNode.position = SCNVector3(0, 0.08, 1.7)
        root.addChildNode(stepNode)
    }

    private func makeTree(x: Float, z: Float) {
        let trunk = SCNCylinder(radius: 0.15, height: 1.25)
        trunk.materials = [material(UIColor(red: 0.38, green: 0.22, blue: 0.12, alpha: 1))]
        let t = SCNNode(geometry: trunk)
        t.position = SCNVector3(x, 0.62, z)
        scene.rootNode.addChildNode(t)
        for (y, radius, color): (Float, CGFloat, UIColor) in [
            (1.45, 0.72, UIColor(red: 0.17, green: 0.52, blue: 0.29, alpha: 1)),
            (2.05, 0.53, UIColor(red: 0.22, green: 0.62, blue: 0.34, alpha: 1))
        ] {
            let crown = SCNSphere(radius: radius)
            crown.materials = [material(color)]
            let c = SCNNode(geometry: crown)
            c.position = SCNVector3(x, y, z)
            scene.rootNode.addChildNode(c)
        }
    }

    private func makeLamp(x: Float, z: Float) {
        let pole = SCNCylinder(radius: 0.055, height: 3.0)
        pole.materials = [material(UIColor(white: 0.16, alpha: 1))]
        let p = SCNNode(geometry: pole)
        p.position = SCNVector3(x, 1.5, z)
        scene.rootNode.addChildNode(p)
        let bulb = SCNSphere(radius: 0.19)
        bulb.materials = [material(UIColor(red: 1, green: 0.83, blue: 0.42, alpha: 1))]
        let b = SCNNode(geometry: bulb)
        b.position = SCNVector3(x, 3.05, z)
        scene.rootNode.addChildNode(b)
    }

    private func makeBench(x: Float, z: Float) {
        let wood = UIColor(red: 0.42, green: 0.24, blue: 0.13, alpha: 1)
        let seat = SCNBox(width: 1.5, height: 0.13, length: 0.48, chamferRadius: 0.04)
        seat.materials = [material(wood)]
        let s = SCNNode(geometry: seat)
        s.position = SCNVector3(x, 0.55, z)
        scene.rootNode.addChildNode(s)
        for dx: Float in [-0.58, 0.58] {
            let leg = SCNCylinder(radius: 0.055, height: 0.55)
            leg.materials = [material(UIColor.darkGray)]
            let l = SCNNode(geometry: leg)
            l.position = SCNVector3(x + dx, 0.28, z)
            scene.rootNode.addChildNode(l)
        }
    }

    private func makeFountain() {
        let base = SCNCylinder(radius: 1.45, height: 0.28)
        base.materials = [material(UIColor(red: 0.65, green: 0.68, blue: 0.66, alpha: 1))]
        let n = SCNNode(geometry: base)
        n.position = SCNVector3(11, 0.14, -1)
        scene.rootNode.addChildNode(n)
        let water = SCNCylinder(radius: 1.18, height: 0.08)
        water.materials = [material(UIColor(red: 0.15, green: 0.66, blue: 0.82, alpha: 1), roughness: 0.2)]
        let w = SCNNode(geometry: water)
        w.position = SCNVector3(11, 0.31, -1)
        scene.rootNode.addChildNode(w)
        let center = SCNCone(topRadius: 0.08, bottomRadius: 0.30, height: 0.85)
        center.materials = [material(UIColor(red: 0.78, green: 0.80, blue: 0.77, alpha: 1))]
        let c = SCNNode(geometry: center)
        c.position = SCNVector3(11, 0.76, -1)
        scene.rootNode.addChildNode(c)
    }

    private func makePlayer() {
        player.name = "yousef-player"
        player.position = SCNVector3(0, 0, 5)
        scene.rootNode.addChildNode(player)

        // A friendly little adventurer with a cap, face, jacket, arms and animated legs.
        let skin = UIColor(red: 0.91, green: 0.68, blue: 0.48, alpha: 1)
        let shirt = UIColor(red: 0.08, green: 0.48, blue: 0.78, alpha: 1)
        let body = SCNCapsule(capRadius: 0.34, height: 1.05)
        body.materials = [material(shirt)]
        let torso = SCNNode(geometry: body)
        torso.position.y = 0.98
        player.addChildNode(torso)

        let head = SCNSphere(radius: 0.37)
        head.materials = [material(skin)]
        let face = SCNNode(geometry: head)
        face.position = SCNVector3(0, 1.78, 0.03)
        player.addChildNode(face)

        let hair = SCNSphere(radius: 0.385)
        hair.materials = [material(UIColor(red: 0.12, green: 0.09, blue: 0.07, alpha: 1))]
        let hairNode = SCNNode(geometry: hair)
        hairNode.scale = SCNVector3(1, 0.43, 1)
        hairNode.position = SCNVector3(0, 2.02, -0.02)
        player.addChildNode(hairNode)

        let cap = SCNCylinder(radius: 0.39, height: 0.12)
        cap.materials = [material(UIColor(red: 0.93, green: 0.47, blue: 0.12, alpha: 1))]
        let capNode = SCNNode(geometry: cap)
        capNode.position.y = 2.12
        player.addChildNode(capNode)
        let brim = SCNBox(width: 0.54, height: 0.045, length: 0.27, chamferRadius: 0.05)
        brim.materials = [material(UIColor(red: 0.93, green: 0.47, blue: 0.12, alpha: 1))]
        let brimNode = SCNNode(geometry: brim)
        brimNode.position = SCNVector3(0, 2.08, 0.28)
        player.addChildNode(brimNode)

        for x: Float in [-0.13, 0.13] {
            let eye = SCNSphere(radius: 0.045)
            eye.materials = [material(.black)]
            let e = SCNNode(geometry: eye)
            e.position = SCNVector3(x, 1.82, 0.365)
            player.addChildNode(e)
        }

        for x: Float in [-0.42, 0.42] {
            let arm = SCNCapsule(capRadius: 0.105, height: 0.68)
            arm.materials = [material(shirt)]
            let a = SCNNode(geometry: arm)
            a.position = SCNVector3(x, 1.0, 0)
            a.eulerAngles.z = x < 0 ? -0.18 : 0.18
            a.name = x < 0 ? "left-arm" : "right-arm"
            player.addChildNode(a)
        }

        for x: Float in [-0.19, 0.19] {
            let leg = SCNCapsule(capRadius: 0.13, height: 0.70)
            leg.materials = [material(UIColor(red: 0.12, green: 0.18, blue: 0.28, alpha: 1))]
            let l = SCNNode(geometry: leg)
            l.position = SCNVector3(x, 0.35, 0)
            l.name = x < 0 ? "left-leg" : "right-leg"
            player.addChildNode(l)
            let shoe = SCNBox(width: 0.28, height: 0.13, length: 0.42, chamferRadius: 0.07)
            shoe.materials = [material(UIColor.white)]
            let sh = SCNNode(geometry: shoe)
            sh.position = SCNVector3(x, 0.07, 0.10)
            player.addChildNode(sh)
        }
    }

    private func makeCoins() {
        let places: [SCNVector3] = [
            SCNVector3(-2.0, 0.85, 0), SCNVector3(2.0, 0.85, -7),
            SCNVector3(-2.0, 0.85, -12), SCNVector3(0, 0.85, 11),
            SCNVector3(9, 0.85, 5), SCNVector3(-9, 0.85, 6)
        ]
        for (index, position) in places.enumerated() {
            let coin = SCNCylinder(radius: 0.28, height: 0.10)
            coin.materials = [material(UIColor.systemYellow, roughness: 0.25)]
            let node = SCNNode(geometry: coin)
            node.name = "coin-\(index)"
            node.position = position
            node.eulerAngles.x = .pi / 2
            node.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 1.6)))
            scene.rootNode.addChildNode(node)
        }
    }

    func walk(horizontal: Float, forward: Float) {
        let magnitude = sqrt(horizontal * horizontal + forward * forward)
        guard magnitude > 0.12 else { return }
        let now = Date()
        let delta = min(Float(now.timeIntervalSince(lastMove)), 0.06)
        lastMove = now
        let speed: Float = 5.2
        let dx = horizontal / max(1, magnitude) * speed * delta
        let dz = -forward / max(1, magnitude) * speed * delta
        let nextX = max(-17, min(17, player.position.x + dx))
        let nextZ = max(-18, min(18, player.position.z + dz))
        player.position = SCNVector3(nextX, player.position.y, nextZ)
        player.eulerAngles.y = atan2(dx, -dz)
        animateWalk()
        updateCamera()
    }

    private func animateWalk() {
        let t = Float(CACurrentMediaTime())
        if let left = player.childNode(withName: "left-leg", recursively: false),
           let right = player.childNode(withName: "right-leg", recursively: false),
           let leftArm = player.childNode(withName: "left-arm", recursively: false),
           let rightArm = player.childNode(withName: "right-arm", recursively: false) {
            left.eulerAngles.x = sin(t * 11) * 0.48
            right.eulerAngles.x = -sin(t * 11) * 0.48
            leftArm.eulerAngles.x = -sin(t * 11) * 0.30
            rightArm.eulerAngles.x = sin(t * 11) * 0.30
        }
    }

    func stopWalking() {
        for name in ["left-leg", "right-leg", "left-arm", "right-arm"] {
            player.childNode(withName: name, recursively: false)?.runAction(.rotateTo(x: 0, y: 0, z: 0, duration: 0.12))
        }
    }

    func jump() {
        guard !isJumping else { return }
        isJumping = true
        let up = SCNAction.moveBy(x: 0, y: 1.15, z: 0, duration: 0.24)
        up.timingMode = .easeOut
        let down = SCNAction.moveBy(x: 0, y: -1.15, z: 0, duration: 0.28)
        down.timingMode = .easeIn
        player.runAction(.sequence([up, down, .run { [weak self] _ in self?.isJumping = false }]), forKey: "jump")
    }

    func reset() {
        player.removeAllActions()
        player.position = SCNVector3(0, 0, 5)
        player.eulerAngles = SCNVector3Zero
        isJumping = false
        lastMove = .distantPast
        for node in scene.rootNode.childNodes where node.name?.hasPrefix("coin-") == true {
            node.isHidden = false
        }
        updateCamera()
    }

    private func updateCamera() {
        cameraNode.position = SCNVector3(player.position.x, player.position.y + 6.1, player.position.z + 9.0)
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
        view.backgroundColor = UIColor(red: 0.48, green: 0.73, blue: 0.88, alpha: 1)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        if uiView.scene !== scene { uiView.scene = scene }
    }
}
