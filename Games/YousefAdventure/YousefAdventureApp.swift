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
    @State private var isRunning = false
    @State private var showCustomization = false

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
                        Button { showCustomization = true } label: {
                            Image(systemName: "person.crop.circle.badge.gearshape")
                                .font(.system(size: 19, weight: .bold))
                                .padding(11).background(.white.opacity(0.10), in: Circle())
                        }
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

                    HStack(spacing: 12) {
                        joystickPad
                        Spacer(minLength: 2)
                        Button { isRunning.toggle() } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "figure.run").font(.system(size: 21, weight: .black))
                                Text(isRunning ? "إيقاف الركض" : "ركض").font(.system(size: 10, weight: .bold))
                            }
                            .foregroundStyle(isRunning ? .black : .white)
                            .frame(width: 66, height: 66)
                            .background(isRunning ? Color.yellow : Color.white.opacity(0.12), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.25), lineWidth: 1.5))
                        }.buttonStyle(.plain)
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
        .sheet(isPresented: $showCustomization) {
            CharacterCustomizationView(game: game)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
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
                    game.walk(horizontal: Float(dx / 34), forward: Float(-dy / 34), sprint: isRunning)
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

        // Procedural humanoid rig: torso, head, shoulder pivots, hip pivots and articulated knees.
        let skin = UIColor(red: 0.72, green: 0.49, blue: 0.34, alpha: 1)
        let shirt = UIColor(red: 0.12, green: 0.31, blue: 0.48, alpha: 1)
        let pants = UIColor(red: 0.10, green: 0.14, blue: 0.20, alpha: 1)
        let hairColor = UIColor(red: 0.075, green: 0.055, blue: 0.045, alpha: 1)

        func capsule(_ name: String, radius: CGFloat, height: CGFloat, color: UIColor, at position: SCNVector3, under parent: SCNNode) -> SCNNode {
            let geometry = SCNCapsule(capRadius: radius, height: height)
            geometry.materials = [material(color, roughness: 0.72)]
            let node = SCNNode(geometry: geometry)
            node.name = name
            node.position = position
            parent.addChildNode(node)
            return node
        }
        func sphere(_ name: String, radius: CGFloat, color: UIColor, at position: SCNVector3, scale: SCNVector3 = SCNVector3(1, 1, 1), under parent: SCNNode) -> SCNNode {
            let geometry = SCNSphere(radius: radius)
            geometry.materials = [material(color, roughness: 0.68)]
            let node = SCNNode(geometry: geometry)
            node.name = name
            node.position = position
            node.scale = scale
            parent.addChildNode(node)
            return node
        }

        let torso = capsule("shirt-mesh", radius: 0.34, height: 1.02, color: shirt, at: SCNVector3(0, 1.08, 0), under: player)
        torso.scale = SCNVector3(1.12, 1.0, 0.72)
        let collar = SCNCylinder(radius: 0.19, height: 0.09)
        collar.materials = [material(UIColor(red: 0.82, green: 0.78, blue: 0.68, alpha: 1))]
        let collarNode = SCNNode(geometry: collar)
        collarNode.position = SCNVector3(0, 1.59, 0)
        player.addChildNode(collarNode)

        let headRoot = SCNNode()
        headRoot.name = "head-pivot"
        headRoot.position = SCNVector3(0, 1.73, 0)
        player.addChildNode(headRoot)
        sphere("face-mesh", radius: 0.34, color: skin, at: SCNVector3(0, 0.16, 0.025), under: headRoot)
        sphere("hair-mesh", radius: 0.355, color: hairColor, at: SCNVector3(0, 0.34, -0.045), scale: SCNVector3(1.0, 0.50, 1.0), under: headRoot)
        sphere("ear-left", radius: 0.075, color: skin, at: SCNVector3(-0.33, 0.14, 0), under: headRoot)
        sphere("ear-right", radius: 0.075, color: skin, at: SCNVector3(0.33, 0.14, 0), under: headRoot)
        sphere("nose", radius: 0.065, color: skin, at: SCNVector3(0, 0.12, 0.345), scale: SCNVector3(0.72, 0.82, 0.75), under: headRoot)
        for x: Float in [-0.125, 0.125] {
            sphere("eye", radius: 0.035, color: UIColor(white: 0.07, alpha: 1), at: SCNVector3(x, 0.19, 0.335), under: headRoot)
            let brow = SCNBox(width: 0.105, height: 0.025, length: 0.025, chamferRadius: 0.01)
            brow.materials = [material(hairColor)]
            let browNode = SCNNode(geometry: brow)
            browNode.position = SCNVector3(x, 0.255, 0.33)
            headRoot.addChildNode(browNode)
        }

        let cap = SCNSphere(radius: 0.37)
        cap.materials = [material(UIColor(red: 0.16, green: 0.34, blue: 0.52, alpha: 1))]
        let capNode = SCNNode(geometry: cap)
        capNode.name = "cap-mesh"
        capNode.scale = SCNVector3(1, 0.35, 1)
        capNode.position = SCNVector3(0, 0.40, -0.025)
        headRoot.addChildNode(capNode)

        // Backpack adds a recognizable silhouette and is independently customizable.
        let pack = SCNBox(width: 0.48, height: 0.62, length: 0.22, chamferRadius: 0.10)
        pack.materials = [material(UIColor(red: 0.22, green: 0.25, blue: 0.20, alpha: 1))]
        let backpack = SCNNode(geometry: pack)
        backpack.name = "backpack-mesh"
        backpack.position = SCNVector3(0, 1.13, -0.34)
        player.addChildNode(backpack)

        for side: Float in [-1, 1] {
            let shoulder = SCNNode()
            shoulder.name = side < 0 ? "left-arm-pivot" : "right-arm-pivot"
            shoulder.position = SCNVector3(side * 0.40, 1.48, 0)
            player.addChildNode(shoulder)
            capsule("sleeve", radius: 0.115, height: 0.55, color: shirt, at: SCNVector3(0, -0.27, 0), under: shoulder)
            let elbow = SCNNode()
            elbow.position = SCNVector3(0, -0.53, 0)
            shoulder.addChildNode(elbow)
            capsule("forearm", radius: 0.085, height: 0.43, color: skin, at: SCNVector3(0, -0.20, 0), under: elbow)
            sphere("hand", radius: 0.095, color: skin, at: SCNVector3(0, -0.44, 0.015), under: elbow)

            let hip = SCNNode()
            hip.name = side < 0 ? "left-leg-pivot" : "right-leg-pivot"
            hip.position = SCNVector3(side * 0.19, 0.78, 0)
            player.addChildNode(hip)
            capsule("pants-mesh", radius: 0.14, height: 0.62, color: pants, at: SCNVector3(0, -0.29, 0), under: hip)
            let knee = SCNNode()
            knee.name = side < 0 ? "left-knee-pivot" : "right-knee-pivot"
            knee.position = SCNVector3(0, -0.57, 0)
            hip.addChildNode(knee)
            capsule("lower-leg", radius: 0.105, height: 0.48, color: pants, at: SCNVector3(0, -0.22, 0), under: knee)
            let shoe = SCNBox(width: 0.27, height: 0.14, length: 0.40, chamferRadius: 0.06)
            shoe.materials = [material(UIColor(red: 0.84, green: 0.83, blue: 0.77, alpha: 1))]
            let shoeNode = SCNNode(geometry: shoe)
            shoeNode.name = "shoe-mesh"
            shoeNode.position = SCNVector3(0, -0.14, 0.10)
            knee.addChildNode(shoeNode)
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

    func walk(horizontal: Float, forward: Float, sprint: Bool = false) {
        let magnitude = sqrt(horizontal * horizontal + forward * forward)
        guard magnitude > 0.12 else { return }
        let now = Date()
        let delta = min(Float(now.timeIntervalSince(lastMove)), 0.06)
        lastMove = now
        let speed: Float = sprint ? 8.2 : 4.3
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
        let swing = sin(t * 10.5) * 0.62
        player.childNode(withName: "left-leg-pivot", recursively: false)?.eulerAngles.x = swing
        player.childNode(withName: "right-leg-pivot", recursively: false)?.eulerAngles.x = -swing
        player.childNode(withName: "left-arm-pivot", recursively: false)?.eulerAngles.x = -swing * 0.58
        player.childNode(withName: "right-arm-pivot", recursively: false)?.eulerAngles.x = swing * 0.58
        player.childNode(withName: "head-pivot", recursively: false)?.eulerAngles.x = sin(t * 10.5 * 2) * 0.018
    }

    func stopWalking() {
        for name in ["left-leg-pivot", "right-leg-pivot", "left-arm-pivot", "right-arm-pivot", "head-pivot"] {
            player.childNode(withName: name, recursively: false)?.runAction(.rotateTo(x: 0, y: 0, z: 0, duration: 0.16))
        }
    }

    func applyCustomization(outfit: Int, capEnabled: Bool, backpackEnabled: Bool) {
        let palettes: [(UIColor, UIColor)] = [
            (UIColor(red: 0.12, green: 0.31, blue: 0.48, alpha: 1), UIColor(red: 0.10, green: 0.14, blue: 0.20, alpha: 1)),
            (UIColor(red: 0.35, green: 0.39, blue: 0.22, alpha: 1), UIColor(red: 0.20, green: 0.22, blue: 0.17, alpha: 1)),
            (UIColor(red: 0.48, green: 0.18, blue: 0.16, alpha: 1), UIColor(red: 0.18, green: 0.16, blue: 0.18, alpha: 1)),
            (UIColor(red: 0.22, green: 0.24, blue: 0.31, alpha: 1), UIColor(red: 0.12, green: 0.13, blue: 0.18, alpha: 1))
        ]
        let palette = palettes[max(0, min(palettes.count - 1, outfit))]
        player.enumerateChildNodes { node, _ in
            if node.name == "shirt-mesh" || node.name == "sleeve" {
                node.geometry?.firstMaterial?.diffuse.contents = palette.0
            } else if node.name == "pants-mesh" || node.name == "lower-leg" {
                node.geometry?.firstMaterial?.diffuse.contents = palette.1
            }
        }
        player.childNode(withName: "cap-mesh", recursively: true)?.isHidden = !capEnabled
        player.childNode(withName: "backpack-mesh", recursively: true)?.isHidden = !backpackEnabled
    }

    func jump() {
        guard !isJumping else { return }
        isJumping = true
        player.childNode(withName: "left-arm-pivot", recursively: false)?.runAction(.rotateTo(x: -1.0, y: 0, z: 0, duration: 0.12))
        player.childNode(withName: "right-arm-pivot", recursively: false)?.runAction(.rotateTo(x: -1.0, y: 0, z: 0, duration: 0.12))
        let up = SCNAction.moveBy(x: 0, y: 1.15, z: 0, duration: 0.24)
        up.timingMode = .easeOut
        let down = SCNAction.moveBy(x: 0, y: -1.15, z: 0, duration: 0.28)
        down.timingMode = .easeIn
        player.runAction(.sequence([up, down, .run { [weak self] _ in
            self?.isJumping = false
            self?.stopWalking()
        }]), forKey: "jump")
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
        let yaw = player.eulerAngles.y
        let followDistance: Float = 9.0
        cameraNode.position = SCNVector3(
            player.position.x - sin(yaw) * followDistance,
            player.position.y + 6.1,
            player.position.z + cos(yaw) * followDistance
        )
    }
}


struct CharacterCustomizationView: View {
    let game: AdventureGame
    @Environment(\.dismiss) private var dismiss
    @State private var outfit = 0
    @State private var capEnabled = true
    @State private var backpackEnabled = true

    private let outfits: [(String, Color)] = [
        ("أزرق مغامر", Color(red: 0.12, green: 0.31, blue: 0.48)),
        ("زي استكشاف", Color(red: 0.35, green: 0.39, blue: 0.22)),
        ("أحمر", Color(red: 0.48, green: 0.18, blue: 0.16)),
        ("داكن", Color(red: 0.22, green: 0.24, blue: 0.31))
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("اختر مظهر يوسف").font(.system(size: 22, weight: .black))
                Text("تغييرات مباشرة على الشخصية داخل العالم ثلاثي الأبعاد")
                    .font(.system(size: 13)).foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(outfits.indices, id: \.self) { index in
                        Button {
                            outfit = index
                            apply()
                        } label: {
                            HStack(spacing: 10) {
                                Circle().fill(outfits[index].1).frame(width: 27, height: 27)
                                Text(outfits[index].0).font(.system(size: 13, weight: .bold))
                                Spacer()
                                if outfit == index { Image(systemName: "checkmark.circle.fill") }
                            }
                            .foregroundStyle(.primary)
                            .padding(12)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(outfit == index ? Color.blue : Color.clear, lineWidth: 2))
                        }.buttonStyle(.plain)
                    }
                }
                Toggle("إظهار القبعة", isOn: $capEnabled).onChange(of: capEnabled) { _, _ in apply() }
                Toggle("إظهار حقيبة الظهر", isOn: $backpackEnabled).onChange(of: backpackEnabled) { _, _ in apply() }
                Spacer()
                Button("تم") { dismiss() }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(Color.blue, in: Capsule())
            }
            .padding(22)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("إغلاق") { dismiss() }
                }
            }
            .onAppear { apply() }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func apply() {
        game.applyCustomization(outfit: outfit, capEnabled: capEnabled, backpackEnabled: backpackEnabled)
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
