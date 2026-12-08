; Copyright (c) 2026 Kirk Rader

(module fifo racket/base

  (provide fifo-empty?
           fifo-length
           fifo-pop!
           fifo-push!
           make-fifo)

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  ; Return #t if the given FIFO contains elements, #f otherwise.
  (define (fifo-empty? fifo)
    (null? (vector-ref fifo 0)))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (define (fifo-length fifo)
    (let loop ((ml (vector-ref fifo 0))
               (count 0))
      (if (mpair? ml)
          (loop (mcdr ml) (+ count 1))
          count)))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (define (fifo-pop! fifo)
    (define head (vector-ref fifo 0))
    (when (mpair? head)
      (define element (mcar head))
      (vector-set! fifo 0 (mcdr head))
      (unless (mpair? (vector-ref fifo 0))
        (vector-set! fifo 1 '()))
      element))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (define (fifo-push! fifo element)
    (define tail (vector-ref fifo 1))
    (define entry (mcons element '()))
    (cond
      [(mpair? tail)
       (set-mcdr! tail entry)
       (vector-set! fifo 1 (mcdr tail))]
      [else
       (vector-set! fifo 0 entry)
       (vector-set! fifo 1 entry)]))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (define (make-fifo . elements)
    (let ((fifo (vector '() '())))
      (for-each (lambda (element) (fifo-push! fifo element)) elements)
      fifo))

  (module+ test

    (require rackunit)

    (let ((fifo (make-fifo 0 1 2)))

      (check-= (fifo-length fifo) 3 0)
      (check-= (fifo-pop! fifo) 0 0)
      (check-= (fifo-pop! fifo) 1 0)
      (check-= (fifo-pop! fifo) 2 0)
      (check-= (fifo-length fifo) 0 0)
      (fifo-push! fifo (void))
      (fifo-push! fifo 'a)
      (check-= (fifo-length fifo) 2 0)
      (check-eq? (fifo-pop! fifo) (void))
      (check-eq? (fifo-pop! fifo) 'a)
      (check-= (fifo-length fifo) 0 0)
      (check-eq? (fifo-pop! fifo) (void))))

  (module+ main

    (let ((fifo (make-fifo 0 1 2)))
      (let loop ((empty (fifo-empty? fifo)))
        (unless empty
          (displayln (fifo-pop! fifo))
          (loop (fifo-empty? fifo)))))))