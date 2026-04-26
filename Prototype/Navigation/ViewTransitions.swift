//
//  ViewTransitions.swift
//  Created by Dima Bykov on 26/04/2026.
//
//  Custom UIViewControllerAnimatedTransitioning implementations.
//

import UIKit

final class SideAnimator: NSObject, UIViewControllerAnimatedTransitioning {
 
    enum Direction {
        case leftToRight   // new view enters from left  (e.g. Plan → Things)
        case rightToLeft   // new view enters from right (e.g. Plan → Chat)
    }
 
    let direction: Direction
    let duration: TimeInterval
 
    init(direction: Direction, duration: TimeInterval = 0.35) {
        self.direction = direction
        self.duration = duration
    }
 
    func transitionDuration(using ctx: UIViewControllerContextTransitioning?) -> TimeInterval {
        duration
    }
 
    func animateTransition(using ctx: UIViewControllerContextTransitioning) {
        guard let fromVC = ctx.viewController(forKey: .from),
              let toVC   = ctx.viewController(forKey: .to)
        else { ctx.completeTransition(false); return }
 
        let container = ctx.containerView
        let width = container.bounds.width
        let sign: CGFloat = (direction == .leftToRight) ? -1 : 1
 
        let incoming = toVC.view!
        let outgoing = fromVC.view!
 
        container.addSubview(incoming)
        incoming.transform = CGAffineTransform(translationX: sign * width, y: 0)
        outgoing.transform = .identity
 
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: [.curveEaseOut],
            animations: {
                incoming.transform = .identity
                outgoing.transform = CGAffineTransform(translationX: -sign * width * 0.3, y: 0)
            },
            completion: { _ in
                outgoing.transform = .identity
                outgoing.removeFromSuperview()
                ctx.completeTransition(!ctx.transitionWasCancelled)
            }
        )
    }
}
