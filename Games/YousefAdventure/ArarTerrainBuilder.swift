import SceneKit
import UIKit

/// Procedural, lightweight northern-Saudi desert terrain for the Yousef Adventure SceneKit world.
/// No buildings, roads, vehicles, props, or decorative structures are generated.
enum ArarTerrainBuilder {
    static let halfExtent: Float = 52
    private static let resolution = 150

    static func height(x: Float, z: Float) -> Float {
        let broad = sin(x * 0.105 + 0.4) * 0.78 + cos(z * 0.092 - 0.7) * 0.62
        let rolling = sin((x + z) * 0.19) * 0.24 + cos((x - z) * 0.16) * 0.20
        let fine = sin(x * 0.43 + z * 0.31) * 0.075 + cos(z * 0.51 - x * 0.22) * 0.055
        let wadiLine = abs(sin(x * 0.055 + sin(z * 0.035) * 1.8))
        let wadi = -0.72 * exp(-pow((wadiLine - 0.16) * 8.0, 2))
        let ridge = 0.72 * exp(-pow((sin(z * 0.035 + x * 0.018) - 0.55) * 2.7, 2))
        return max(-1.35, min(2.8, broad + rolling + fine + wadi + ridge))
    }

    static func addTerrain(to parent: SCNNode) {
        let root = SCNNode()
        root.name = "WORLD_ROOT"
        parent.addChildNode(root)

        let terrainRoot = SCNNode()
        terrainRoot.name = "TERRAIN_ROOT"
        root.addChildNode(terrainRoot)

        let n = resolution
        let side = n + 1
        var vertices: [SCNVector3] = []
        var colors: [SIMD4<Float>] = []
        vertices.reserveCapacity(side * side)
        colors.reserveCapacity(side * side)

        for iz in 0...n {
            let z = -halfExtent + (2 * halfExtent * Float(iz) / Float(n))
            for ix in 0...n {
                let x = -halfExtent + (2 * halfExtent * Float(ix) / Float(n))
                let y = height(x: x, z: z)
                vertices.append(SCNVector3(x, y, z))
                colors.append(surfaceColor(x: x, z: z, elevation: y))
            }
        }

        var indices: [UInt32] = []
        indices.reserveCapacity(n * n * 6)
        for z in 0..<n {
            for x in 0..<n {
                let a = UInt32(z * side + x)
                let b = a + 1
                let c = a + UInt32(side)
                let d = c + 1
                indices.append(contentsOf: [a, c, b, b, c, d])
            }
        }

        let vertexData = vertices.withUnsafeBufferPointer { Data(buffer: $0) }
        let colorData = colors.withUnsafeBufferPointer { Data(buffer: $0) }
        let indexData = indices.withUnsafeBufferPointer { Data(buffer: $0) }

        let vertexSource = SCNGeometrySource(
            data: vertexData, semantic: .vertex, vectorCount: vertices.count,
            usesFloatComponents: true, componentsPerVector: 3,
            bytesPerComponent: MemoryLayout<Float>.size,
            dataOffset: 0, dataStride: MemoryLayout<SCNVector3>.stride
        )
        let colorSource = SCNGeometrySource(
            data: colorData, semantic: .color, vectorCount: colors.count,
            usesFloatComponents: true, componentsPerVector: 4,
            bytesPerComponent: MemoryLayout<Float>.size,
            dataOffset: 0, dataStride: MemoryLayout<SIMD4<Float>>.stride
        )
        let element = SCNGeometryElement(
            data: indexData, primitiveType: .triangles,
            primitiveCount: indices.count / 3, bytesPerIndex: MemoryLayout<UInt32>.size
        )
        let geometry = SCNGeometry(sources: [vertexSource, colorSource], elements: [element])
        let material = SCNMaterial()
        material.name = "NorthernSaudiDesert_PBR"
        material.lightingModel = .physicallyBased
        material.diffuse.contents = UIColor.white
        material.roughness.contents = 0.94
        material.metalness.contents = 0.0
        material.isDoubleSided = true
        geometry.materials = [material]

        let surface = SCNNode(geometry: geometry)
        surface.name = "COL_GROUND"
        surface.castsShadow = false
        terrainRoot.addChildNode(surface)

        // Distant natural escarpments: broad low-poly ridges integrated into the landscape silhouette.
        addHorizonRidges(to: terrainRoot)

        let ambientFloor = SCNFloor()
        ambientFloor.reflectivity = 0
        ambientFloor.firstMaterial = material
        let safety = SCNNode(geometry: ambientFloor)
        safety.name = "TERRAIN_FALLBACK"
        safety.position.y = -1.55
        terrainRoot.addChildNode(safety)
    }

    private static func surfaceColor(x: Float, z: Float, elevation: Float) -> SIMD4<Float> {
        let gravel = abs(sin(x * 0.73 + z * 0.41) * cos(z * 0.61 - x * 0.29))
        let greenMask = sin(x * 0.13 + z * 0.07) * cos(z * 0.12 - x * 0.09)
        let green = greenMask > 0.66 && gravel < 0.56
        let rocky = gravel > 0.78 || elevation > 1.65
        let base: SIMD3<Float>
        if green {
            base = SIMD3<Float>(0.43, 0.48, 0.29) // sparse seasonal desert grass
        } else if rocky {
            base = SIMD3<Float>(0.43, 0.39, 0.30) // exposed stone and gravel
        } else {
            base = SIMD3<Float>(0.70, 0.59, 0.43) // sandy loam
        }
        let variation = 0.94 + 0.08 * (0.5 + 0.5 * sin(x * 0.37 + z * 0.22))
        return SIMD4<Float>(base.x * variation, base.y * variation, base.z * variation, 1)
    }

    private static func addHorizonRidges(to parent: SCNNode) {
        let ridgeMaterial = SCNMaterial()
        ridgeMaterial.diffuse.contents = UIColor(red: 0.48, green: 0.40, blue: 0.31, alpha: 1)
        ridgeMaterial.roughness.contents = 1.0
        ridgeMaterial.lightingModel = .physicallyBased

        for side: Float in [-1, 1] {
            let ridge = SCNCone(topRadius: 0.2, bottomRadius: 19, height: 8.5)
            ridge.materials = [ridgeMaterial]
            let node = SCNNode(geometry: ridge)
            node.name = "DISTANT_NATURAL_RIDGE"
            node.position = SCNVector3(side * 57, 1.8, -48)
            node.scale = SCNVector3(2.4, 1, 0.58)
            parent.addChildNode(node)
        }
    }
}
