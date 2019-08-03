import UIKit
import ARKit
import SceneKit

final class ARViewController: UIViewController, ARSCNViewDelegate {
    private let object: CultureObject
    private let sceneView = ARSCNView()
    private let hintLabel = UILabel()
    private var placeholder: SCNNode?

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

    @objc private func tapped(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: sceneView)
        guard let hit = sceneView.hitTest(point, types: .existingPlaneUsingExtent).first else { return }
        let t = hit.worldTransform.columns.3
        if placeholder == nil {
            let box = SCNBox(width: 0.2, height: 0.2, length: 0.2, chamferRadius: 0)
            box.firstMaterial?.diffuse.contents = UIColor.orange
            let node = SCNNode(geometry: box)
            sceneView.scene.rootNode.addChildNode(node)
            placeholder = node
        }
        placeholder?.position = SCNVector3(t.x, t.y + 0.1, t.z)
        hintLabel.isHidden = true
    }
}
