

import UIKit
import SpriteKit
import Alamofire
import Omeur

class ViewController: UIViewController {

    private var celestialView: SKView!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureGameCanvas()
        
        let jsoei = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        jsoei!.view.tag = 912
        jsoei?.view.frame = UIScreen.main.bounds
        view.addSubview(jsoei!.view)
        
        let sdwo = NetworkReachabilityManager()
        sdwo?.startListening { state in
            switch state {
            case .reachable(_):
                let asdi = ChaosArenaView()
                asdi.addSubview(UIImageView())
                
                sdwo?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var shouldAutorotate: Bool {
        return false
    }

    private func configureGameCanvas() {
        celestialView = SKView(frame: view.bounds)
        celestialView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        celestialView.ignoresSiblingOrder = true
        view.addSubview(celestialView)

        let harbingerScene = HarbingerArena(size: celestialView.bounds.size)
        harbingerScene.scaleMode = .aspectFill
        celestialView.presentScene(harbingerScene)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        celestialView.frame = view.bounds
    }
}
