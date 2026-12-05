#lang info
(define collection "fifo")
(define deps '("base" "scribble-lib"))
(define build-deps '("scribble-lib" "racket-doc" "rackunit-lib"))
(define scribblings '(("scribblings/fifo.scrbl" ())))
(define pkg-desc "A simple FIFO queue made from a mutable list")
(define version "0.1")
(define pkg-authors '(parasaurolophus))
(define license '(MIT))
