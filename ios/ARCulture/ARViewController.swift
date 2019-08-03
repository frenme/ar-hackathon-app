import UIKit
import ARKit
import SceneKit

final class ARViewController: UIViewController, ARSCNViewDelegate {
    private let object: CultureObject
    private let sceneView = ARSCNView()
    private let hintLabel = UILabel()
    private let likeButton = UIButton(type: .system)
    private var modelNode: SCNNode?

    init(object: CultureObject) {
        self.object = object
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = object.title
        sceneView.frame = view.bounds
        sceneView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sceneView.delegate = self
        sceneView.autoenablesDefaultLighting = true
        sceneView.debugOptions = [ARSCNDebugOptions.showFeaturePoints]
        view.addSubview(sceneView)

        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        hintLabel.textAlignment = .center
        hintLabel.numberOfLines = 2
        hintLabel.textColor = .white
        hintLabel.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        hintLabel.text = "Point the camera at the floor and tap to place the object"
        view.addSubview(hintLabel)
        NSLayoutConstraint.activate([
            hintLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            hintLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            hintLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12)
        ])

        sceneView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        sceneView.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(panned(_:))))
        sceneView.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(pinched(_:))))

        likeButton.translatesAutoresizingMaskIntoConstraints = false
        likeButton.setTitle("\u{2665} \(object.likes ?? 0)", for: .normal)
        likeButton.setTitleColor(.white, for: .normal)
        likeButton.titleLabel?.font = UIFont.systemFont(ofSize: 24)
        likeButton.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        likeButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        likeButton.addTarget(self, action: #selector(liked), for: .touchUpInside)
        view.addSubview(likeButton)
        NSLayoutConstraint.activate([
            likeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            likeButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])

        loadModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = .horizontal
        sceneView.session.run(configuration)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sceneView.session.pause()
    }

    private func loadModel() {
        hintLabel.text = "Loading the model..."
        ApiClient.shared.downloadModel(of: object) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let url):
                do {
                    let scene = try SCNScene(url: url, options: nil)
                    self.modelNode = ARViewController.makeNode(from: scene)
                    self.hintLabel.text = "Point the camera at the floor and tap to place the object"
                } catch {
                    self.hintLabel.text = "Cannot read the model"
                }
            case .failure:
                self.hintLabel.text = "Cannot download the model"
            }
        }
    }

    private static func makeNode(from scene: SCNScene) -> SCNNode {
        let node = SCNNode()
        scene.rootNode.childNodes.forEach { node.addChildNode($0) }
        let (minV, maxV) = node.boundingBox
        node.pivot = SCNMatrix4MakeTranslation((minV.x + maxV.x) / 2, minV.y, (minV.z + maxV.z) / 2)
        let scale = 0.6 / (maxV.y - minV.y)
        node.scale = SCNVector3(scale, scale, scale)
        return node
    }

    @objc private func tapped(_ gesture: UITapGestureRecognizer) {
        guard let node = modelNode else { return }
        let point = gesture.location(in: sceneView)
        guard let hit = sceneView.hitTest(point, types: .existingPlaneUsingExtent).first else { return }
        let t = hit.worldTransform.columns.3
        if node.parent == nil {
            sceneView.scene.rootNode.addChildNode(node)
        }
        node.position = SCNVector3(t.x, t.y, t.z)
        hintLabel.isHidden = true
    }

    @objc private func panned(_ gesture: UIPanGestureRecognizer) {
        guard let node = modelNode else { return }
        let dx = Float(gesture.translation(in: sceneView).x)
        node.eulerAngles.y += dx * Float.pi / 360
        gesture.setTranslation(.zero, in: sceneView)
    }

    @objc private func pinched(_ gesture: UIPinchGestureRecognizer) {
        guard let node = modelNode else { return }
        let k = Float(gesture.scale)
        node.scale = SCNVector3(node.scale.x * k, node.scale.y * k, node.scale.z * k)
        gesture.scale = 1
    }

    @objc private func liked() {
        ApiClient.shared.like(object.id) { [weak self] result in
            if case .success(let updated) = result {
                self?.likeButton.setTitle("\u{2665} \(updated.likes ?? 0)", for: .normal)
            }
        }
    }
}
