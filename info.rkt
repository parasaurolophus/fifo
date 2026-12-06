#lang info
(define collection "fifo")
(define deps '("base" "scribble-lib"))
(define build-deps '("scribble-lib" "racket-doc" "rackunit-lib" "scribble-math"))
(define scribblings '(("scribblings/fifo.scrbl" ())))
(define pkg-desc "A simple FIFO queue made from a mutable list")
(define version "1.0")
(define pkg-authors '(parasaurolophus))
(define license 'MIT)
