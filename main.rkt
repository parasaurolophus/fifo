; Copyright (c) 2026 Kirk Rader

(module fifo racket/base

  ; To install (from within the package directory):
  ;
  ;     $ raco pkg install
  ;
  ; To install (once uploaded to pkgs.racket-lang.org):
  ;
  ;     $ raco pkg install <<name>>
  ;
  ; To uninstall:
  ;
  ;     $ raco pkg remove <<name>>
  ;
  ; To view documentation:
  ;
  ;     $ raco docs <<name>>
  ;
  ; For your convenience, we have included LICENSE-MIT and LICENSE-APACHE files. If you would prefer
  ; to use a different license, replace those files with the desired license.
  ;
  ; Some users like to add a `private/` directory, place auxiliary files there, and require them in
  ; `main.rkt`.
  ;
  ; See the current version of the racket style guide here:
  ; http://docs.racket-lang.org/style/index.html

  (require racket/contract
           scribble/srcdoc
           (for-doc racket/base scribble/manual))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (provide (proc-doc/names
             fifo-empty? (vector? . -> . boolean?) (fifo)
             ("Return " (racket #t) " if and only if " (racket fifo) " contains any elements, "
              (racket #f) " otherwise.")))

  (define (fifo-empty? fifo)
    (null? (vector-ref fifo 0)))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (provide (proc-doc/names
             fifo-length (vector? . -> . number?) (fifo)
             ("Return the number of elements in " (racket fifo) ".")))

  (define (fifo-length fifo)
    (let loop ((ml (vector-ref fifo 0))
               (count 0))
      (if (mpair? ml)
          (loop (mcdr ml) (+ count 1))
          count)))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (provide (proc-doc/names
             fifo-pop! (vector? . -> . any) (fifo)
             ("Remove and return the next element from " (racket fifo) " or " (racket void))))

  (define (fifo-pop! fifo)
    (define head (vector-ref fifo 0))
    (when (mpair? head)
      (define element (mcar head))
      (vector-set! fifo 0 (mcdr head))
      (unless (mpair? (vector-ref fifo 0))
        (vector-set! fifo 1 '()))
      element))

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  (provide (proc-doc/names
             fifo-push! (vector? any/c . -> . void?) (fifo element)
             ("Add " (racket element) " to the end of " (racket fifo) ".")))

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

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ; The @defproc for make-fifo is in scribblings/fifo.scrbl as a work around for the bugs in proc-doc
  ; in regards to rest parameters.

  (provide make-fifo)

  ;   (provide (proc-doc/names
  ;              make-fifo (-> any/c ... vector?) (elements)
  ;              ("Return a new FIFO initially containing the given " (racket elements))))

  (define/contract (make-fifo . elements)
    (any/c ... . -> . vector?)
    (define fifo (vector '() '()))
    (for-each (lambda (element) (fifo-push! fifo element)) elements)
    fifo)

  (module+ test

    (require rackunit)

    (let ((fifo (make-fifo 0 1 2)))

      (check-= (fifo-length fifo) 3 0)
      (check-= (fifo-pop! fifo) 0 0)
      (check-= (fifo-pop! fifo) 1 0)
      (check-= (fifo-pop! fifo) 2 0)
      (check-= (fifo-length fifo) 0 0)
      (fifo-push! fifo 42)
      (check-= (fifo-length fifo) 1 0)
      (check-= (fifo-pop! fifo) 42 0)
      (check-= (fifo-length fifo) 0 0)
      (check-eq? (fifo-pop! fifo) (void))))

  (module+ main

    (let ((fifo (make-fifo 0 1 2)))
      (let loop ((empty (fifo-empty? fifo)))
        (unless empty
          (displayln (fifo-pop! fifo))
          (loop (fifo-empty? fifo)))))))