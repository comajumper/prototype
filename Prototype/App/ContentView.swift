//
//  PerplexityNavDemo.swift
//  Perplexity-style swipe navigation with SwiftUI screen content.
//
//  Architecture:
//    • UIKit owns the navigation stack and the gesture recognizer
//    • Each screen is a UIHostingController hosting a SwiftUI view
//    • SwiftUI handles all the inner content (state, layout, animation)
//
//  Setup:
//    1. New Xcode project → iOS App → Interface: SwiftUI
//    2. Replace ContentView.swift with this entire file
//    3. Run on simulator or device
//

import SwiftUI
import UIKit


// MARK: - SwiftUI bridge

struct ContentView: View {
    @State private var nav = RootNavigationController()

    var body: some View {
        RootNavigationView(nav: nav).ignoresSafeArea()
    }
}

private struct RootNavigationView: UIViewControllerRepresentable {
    let nav: RootNavigationController

    func makeUIViewController(context: Context) -> UINavigationController { nav }
    func updateUIViewController(_ vc: UINavigationController, context: Context) {}
}


// MARK: - SwiftUI screen content
//
// These are normal SwiftUI views. Add @State, @Bindable, lists, animations,
// whatever you want — they're standard SwiftUI from here down.

struct HomeContent: View {
    @State private var input = ""

    var body: some View {
        VStack {
            Spacer()
            Text("Home")
                .font(.system(size: 32, weight: .semibold))
            Text("swipe right → Library\nswipe left → Discover")
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .opacity(0.5)
                .padding(.top, 8)
            Spacer()
            HStack {
                TextField("Ask anything…", text: $input)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.10).ignoresSafeArea())
    }
}

struct LibraryContent: View {
    private let threads = ["Quick capture", "Tomorrow's tasks", "Weekly review", "Ideas"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Library")
                .font(.system(size: 32, weight: .semibold))
                .padding(.top, 24)
            ForEach(threads, id: \.self) { thread in
                Text(thread)
                    .font(.system(size: 16))
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Divider().background(.white.opacity(0.1))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.10, green: 0.40, blue: 0.36).ignoresSafeArea())
    }
}

struct DiscoverContent: View {
    var onBack: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 16) {
                Text("Discover")
                    .font(.system(size: 32, weight: .semibold))
                Text("swipe right or tap ←")
                    .font(.system(size: 14))
                    .opacity(0.5)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button(action: onBack) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .padding(.leading, 16)
            .padding(.top, 12)
        }
        .foregroundStyle(.white)
        .background(Color(red: 0.55, green: 0.25, blue: 0.15).ignoresSafeArea())
    }
}


// MARK: - View controllers (thin wrappers around the SwiftUI views)

final class HomeViewController: UIHostingController<HomeContent> {
    init() { super.init(rootView: HomeContent()) }
    @MainActor required dynamic init?(coder: NSCoder) { fatalError() }
}

final class LibraryViewController: UIHostingController<LibraryContent> {
    init() { super.init(rootView: LibraryContent()) }
    @MainActor required dynamic init?(coder: NSCoder) { fatalError() }
}

final class DiscoverViewController: UIHostingController<DiscoverContent> {
    init() {
        // Placeholder closure; we set the real one after super.init
        // because we need access to self for navigation.
        super.init(rootView: DiscoverContent(onBack: {}))
        rootView = DiscoverContent(onBack: { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        })
    }
    @MainActor required dynamic init?(coder: NSCoder) { fatalError() }
}


// MARK: - Root navigation controller (owns the global pan gesture)

final class RootNavigationController: UINavigationController, UINavigationControllerDelegate, UIGestureRecognizerDelegate {

    var activeInteraction: UIPercentDrivenInteractiveTransition?

    private var panStarted = false
    private var panAborted = false

    init() {
        super.init(rootViewController: HomeViewController())
        delegate = self
        setNavigationBarHidden(true, animated: false)
        interactivePopGestureRecognizer?.isEnabled = false
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            pan.delegate = self
        
        view.addGestureRecognizer(pan)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            tap.cancelsTouchesInView = false
            tap.delegate = self
        
        view.addGestureRecognizer(tap)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    // Don't intercept touches that land on UIControl (UIKit buttons).
    // SwiftUI Buttons aren't UIControls but they don't fire on pure pans
    // anyway, so this still works for them.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldReceive touch: UITouch) -> Bool {
        if touch.view is UIControl { return false }
        return true
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        let t = g.translation(in: view)
        let v = g.velocity(in: view)

        switch g.state {
        case .began:
            view.endEditing(true)
            panStarted = false
            panAborted = false

        case .changed:
            if !panStarted && !panAborted {
                let absX = abs(t.x)
                let absY = abs(t.y)
                guard absX > 10 else { return }
                guard absX > absY * 1.5 else {
                    panAborted = true
                    return
                }
                guard let topVC = viewControllers.last else {
                    panAborted = true
                    return
                }

                if topVC is HomeViewController {
                    activeInteraction = UIPercentDrivenInteractiveTransition()
                    if t.x > 0 {
                        pushViewController(LibraryViewController(), animated: true)
                    } else {
                        pushViewController(DiscoverViewController(), animated: true)
                    }
                    panStarted = true
                } else if topVC is LibraryViewController, t.x < 0 {
                    activeInteraction = UIPercentDrivenInteractiveTransition()
                    popViewController(animated: true)
                    panStarted = true
                } else if topVC is DiscoverViewController, t.x > 0 {
                    activeInteraction = UIPercentDrivenInteractiveTransition()
                    popViewController(animated: true)
                    panStarted = true
                } else {
                    panAborted = true
                    return
                }

                let progress = max(0, min(1, absX / view.bounds.width))
                activeInteraction?.update(progress)
                return
            }
            if panStarted {
                let progress = max(0, min(1, abs(t.x) / view.bounds.width))
                activeInteraction?.update(progress)
            }

        case .ended, .cancelled:
            if panStarted {
                let progress = max(0, min(1, abs(t.x) / view.bounds.width))
                let commit = progress > 0.4 || abs(v.x) > 500
                commit ? activeInteraction?.finish() : activeInteraction?.cancel()
                activeInteraction = nil
            }
            panStarted = false
            panAborted = false

        default: break
        }
    }

    // MARK: Animator selection

    func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation: UINavigationController.Operation,
        from fromVC: UIViewController, to toVC: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        if fromVC is LibraryViewController || toVC is LibraryViewController {
            return SideAnimator(operation: operation, edge: .left)
        }
        if fromVC is DiscoverViewController || toVC is DiscoverViewController {
            return SideAnimator(operation: operation, edge: .right)
        }
        return nil
    }

    func navigationController(
        _ navigationController: UINavigationController,
        interactionControllerFor animationController: UIViewControllerAnimatedTransitioning
    ) -> UIViewControllerInteractiveTransitioning? {
        return activeInteraction
    }
}


// MARK: - Custom animator (slides VC in/out from a chosen edge with 30 % parallax)

final class SideAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    let operation: UINavigationController.Operation
    let edge: UIRectEdge

    init(operation: UINavigationController.Operation, edge: UIRectEdge) {
        self.operation = operation
        self.edge = edge
    }

    func transitionDuration(using ctx: UIViewControllerContextTransitioning?) -> TimeInterval {
        0.35
    }

    func animateTransition(using ctx: UIViewControllerContextTransitioning) {
        guard let fromVC = ctx.viewController(forKey: .from),
              let toVC   = ctx.viewController(forKey: .to)
        else { ctx.completeTransition(false); return }

        let container = ctx.containerView
        let width = container.bounds.width
        let isPush = (operation == .push)
        let sign: CGFloat = (edge == .left) ? -1 : 1

        let foreground = isPush ? toVC.view!  : fromVC.view!
        let background = isPush ? fromVC.view! : toVC.view!

        if isPush {
            container.addSubview(foreground)
        } else {
            container.insertSubview(background, belowSubview: foreground)
        }

        if isPush {
            foreground.transform = CGAffineTransform(translationX: sign * width, y: 0)
            background.transform = .identity
        } else {
            foreground.transform = .identity
            background.transform = CGAffineTransform(translationX: -sign * width * 0.3, y: 0)
        }

        UIView.animate(
            withDuration: transitionDuration(using: ctx),
            delay: 0,
            options: [.curveEaseOut],
            animations: {
                if isPush {
                    foreground.transform = .identity
                    background.transform = CGAffineTransform(translationX: -sign * width * 0.3, y: 0)
                } else {
                    foreground.transform = CGAffineTransform(translationX: sign * width, y: 0)
                    background.transform = .identity
                }
            },
            completion: { _ in
                foreground.transform = .identity
                background.transform = .identity
                ctx.completeTransition(!ctx.transitionWasCancelled)
            }
        )
    }
}
