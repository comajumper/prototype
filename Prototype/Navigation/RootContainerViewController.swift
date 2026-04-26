//
//  RootContainerViewController.swift
//
//  Three persistent UINavigationControllers (Things / Plan / Chat) live
//  in a fixed horizontal arrangement. Plan is the ground layer.
//  Things and Chat are overlays that slide over Plan with parallax.
//

import UIKit
import SwiftUI

enum Surface: CaseIterable {
    case chat      // left overlay
    case plan      // center (ground, default)
    case things    // right overlay

    var index: Int {
        switch self {
        case .chat:   return 0
        case .plan:   return 1
        case .things: return 2
        }
    }
}

final class RootContainerViewController: UIViewController, UIGestureRecognizerDelegate {
    
    // MARK: - Persistent nav stacks
    
    let thingsNav: UINavigationController
    let planNav:   UINavigationController
    let chatNav:   UINavigationController
    
    private(set) var currentSurface: Surface = .plan
    
    // MARK: - Gesture state
    
    private var panStarted = false
    private var panAborted = false
    private var pendingTarget: Surface?
    private var hapticFired = false
    private let commitHaptic = UIImpactFeedbackGenerator(style: .medium)
    
    // MARK: - Init
    
    init(thingsRoot: UIViewController,
         planRoot:   UIViewController,
         chatRoot:   UIViewController) {
        
        self.thingsNav = Self.makeNav(root: thingsRoot)
        self.planNav   = Self.makeNav(root: planRoot)
        self.chatNav   = Self.makeNav(root: chatRoot)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private static func makeNav(root: UIViewController) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        nav.setNavigationBarHidden(true, animated: false)
        return nav
    }
    
    // MARK: - View lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        // Add all three nav stacks once. Plan at the bottom of the z-order,
        // Things and Chat above it. They never get added or removed again.
        addChild(planNav)
        planNav.view.frame = view.bounds
        planNav.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(planNav.view)
        planNav.didMove(toParent: self)
        
        addChild(thingsNav)
        thingsNav.view.frame = view.bounds
        thingsNav.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(thingsNav.view)
        thingsNav.didMove(toParent: self)
        
        addChild(chatNav)
        chatNav.view.frame = view.bounds
        chatNav.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(chatNav.view)
        chatNav.didMove(toParent: self)
        
        // Match device screen corner radius on the overlays only.
        // Plan stays edge-to-edge (it's the ground layer).
        let cornerRadius: CGFloat = 39
        
        thingsNav.view.layer.cornerRadius = cornerRadius
        thingsNav.view.layer.cornerCurve  = .continuous
        thingsNav.view.layer.masksToBounds = true
        
        chatNav.view.layer.cornerRadius = cornerRadius
        chatNav.view.layer.cornerCurve  = .continuous
        chatNav.view.layer.masksToBounds = true
        
        // Push Things and Chat offscreen so only Plan is visible at start.
        chatNav.view.transform   = CGAffineTransform(translationX: -view.bounds.width, y: 0)
        thingsNav.view.transform = CGAffineTransform(translationX:  view.bounds.width, y: 0)
        
        // One global pan gesture for switching between surfaces.
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.delegate = self
        view.addGestureRecognizer(pan)
        
        commitHaptic.prepare()
    }
    
    // MARK: - Public API
    
    func nav(for surface: Surface) -> UINavigationController {
        switch surface {
        case .things: return thingsNav
        case .plan:   return planNav
        case .chat:   return chatNav
        }
    }
    
    // MARK: - Programmatic switching
    
    func switchTo(_ surface: Surface, animated: Bool = true) {
        guard surface != currentSurface else { return }
        
        // Same haptic as the gesture-based commit
            commitHaptic.impactOccurred()
            commitHaptic.prepare()
        
        let from = currentSurface
        let to = surface
        
        let animations = { [weak self] in
            guard let self else { return }
            self.applyTransforms(currentSurface: to, progress: 0)
        }
        
        if animated {
            UIView.animate(
                withDuration: 0.35,
                delay: 0,
                options: [.curveEaseOut],
                animations: animations,
                completion: { _ in
                    self.currentSurface = to
                }
            )
        } else {
            animations()
            currentSurface = to
        }
        
        _ = from   // silence "unused" if you want; useful later for haptics/logging
    }
    
    // MARK: - Transform math
    //
    // Given a "current" surface and a swipe progress (0 = at current, 1 = at target),
    // assign each of the three views its correct transform.
    //
    // Plan is the ground layer. Things lives offscreen-left when not active.
    // Chat lives offscreen-right when not active.
    
    private func applyTransforms(currentSurface: Surface, progress: CGFloat = 0) {
        let width = view.bounds.width
        let parallax: CGFloat = 0.3
        
        switch currentSurface {
            
        case .plan:
            // Plan visible. Things & Chat parked offscreen.
            planNav.view.transform   = .identity
            chatNav.view.transform = CGAffineTransform(translationX: -width, y: 0)
            thingsNav.view.transform   = CGAffineTransform(translationX:  width, y: 0)
            
        case .chat:
            // Things over Plan. Plan parallaxed right (drifted with the overlay).
            chatNav.view.transform = .identity
            planNav.view.transform   = CGAffineTransform(translationX:  width * parallax, y: 0)
            thingsNav.view.transform   = CGAffineTransform(translationX:  width, y: 0)
            
        case .things:
            // Chat over Plan. Plan parallaxed left.
            thingsNav.view.transform   = .identity
            planNav.view.transform   = CGAffineTransform(translationX: -width * parallax, y: 0)
            chatNav.view.transform = CGAffineTransform(translationX: -width, y: 0)
        }
        
        _ = progress  // used by gesture in next piece; ignored here
    }
    
    // MARK: - Gesture delegate
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldReceive touch: UITouch) -> Bool {
        // Don't intercept taps targeted at UIKit controls.
        if touch.view is UIControl { return false }
        return true
    }
    
    func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
        // Only allow surface switching when current nav stack is at its root.
        // Otherwise let inner navigation own the gesture.
//        nav(for: currentSurface).viewControllers.count == 1
        let depth: Int
            switch currentSurface {
            case .things: depth = AppRouter.shared.thingsDepth
            case .plan:   depth = AppRouter.shared.planDepth
            case .chat:   depth = AppRouter.shared.chatDepth
            }
            return depth == 0
    }
    
    // MARK: - Gesture handler
    
    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        let t = g.translation(in: view)
        let v = g.velocity(in: view)
        let width = view.bounds.width
        
        switch g.state {
            
        case .began:
            view.endEditing(true)
            panStarted = false
            panAborted = false
            pendingTarget = nil
            hapticFired = false
            
        case .changed:
            // Lock-in: decide direction once, then track finger.
            if !panStarted && !panAborted {
                let absX = abs(t.x)
                let absY = abs(t.y)
                guard absX > 10 else { return }
                guard absX > absY * 1.5 else { panAborted = true; return }
                
                pendingTarget = targetSurface(for: t.x)
                guard pendingTarget != nil else { panAborted = true; return }
                panStarted = true
            }
            
            if panStarted, let target = pendingTarget {
                let progress = max(0, min(1, abs(t.x) / width))
                
                // Fire commit haptic the moment we cross the threshold,
                // not on release. Once per swipe.
                if !hapticFired && progress > 0.4 {
                    commitHaptic.impactOccurred()
                    commitHaptic.prepare()   // re-prep for the next swipe
                    hapticFired = true
                }
                
                applyInteractive(from: currentSurface, to: target, progress: progress)
            }
            
        case .ended, .cancelled:
            if panStarted, let target = pendingTarget {
                let progress = max(0, min(1, abs(t.x) / width))
                let commit = progress > 0.4 || abs(v.x) > 500
                
                // Fallback: ensure haptic fires for committed swipes even if
                // .changed never saw a state where willCommit was true.
                if commit && !hapticFired {
                    commitHaptic.impactOccurred()
                    commitHaptic.prepare()
                    hapticFired = true
                }
                
                let finalSurface = commit ? target : currentSurface
                UIView.animate(
                    withDuration: 0.25,
                    delay: 0,
                    options: [.curveEaseOut],
                    animations: { [weak self] in
                        self?.applyTransforms(currentSurface: finalSurface)
                    },
                    completion: { [weak self] _ in
                        self?.currentSurface = finalSurface
                    }
                )
            }
            panStarted = false
            panAborted = false
            pendingTarget = nil
            
        default: break
        }
    }
    
    // MARK: - Gesture math helpers
    
    /// Maps a horizontal translation sign to the surface the user wants to go to.
    /// Returns nil if there's no surface in that direction (already at edge).
    private func targetSurface(for translationX: CGFloat) -> Surface? {
        if translationX > 0 {
            // finger moves right → lower-index = chat
            switch currentSurface {
            case .plan:   return .chat
            case .things: return .plan
            case .chat:   return nil
            }
        } else {
            // finger moves left → higher-index = things
            switch currentSurface {
            case .chat:   return .plan
            case .plan:   return .things
            case .things: return nil
            }
        }
    }
    
    /// Interpolates transforms between two resting states based on progress.
    /// progress 0 = at `from` state, 1 = at `to` state.
    private func applyInteractive(from: Surface, to: Surface, progress: CGFloat) {
        let width = view.bounds.width
        let parallax: CGFloat = 0.3
        
        // For each view, figure out where it sits at progress 0 (the `from` state)
        // and where it should sit at progress 1 (the `to` state), then interpolate.
        for nav in [thingsNav, planNav, chatNav] {
            let surface: Surface = (nav === thingsNav) ? .things
            : (nav === chatNav)   ? .chat
            : .plan
            let start = restingX(of: surface, when: from, width: width, parallax: parallax)
            let end   = restingX(of: surface, when: to,   width: width, parallax: parallax)
            let x = start + (end - start) * progress
            nav.view.transform = CGAffineTransform(translationX: x, y: 0)
        }
    }
    
    /// Where a given surface's view sits horizontally when a particular surface is current.
    private func restingX(of surface: Surface, when current: Surface,
                          width: CGFloat, parallax: CGFloat) -> CGFloat {
        switch (current, surface) {
        // current = plan
        case (.plan, .plan):     return 0
        case (.plan, .chat):     return -width
        case (.plan, .things):   return  width

        // current = chat (Chat over Plan, slid from left)
        case (.chat, .chat):     return 0
        case (.chat, .plan):     return  width * parallax
        case (.chat, .things):   return  width

        // current = things (Things over Plan, slid from right)
        case (.things, .things): return 0
        case (.things, .plan):   return -width * parallax
        case (.things, .chat):   return -width
        }
    }
}
