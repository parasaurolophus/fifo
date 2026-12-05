; Copyright (c) 2026 Kirk Rader

#lang scribble/manual
@require[@scribble/extract
         @for-label[fifo
                    racket/base]]

@title{fifo}
@author{parasaurolophus}

@defmodule[fifo]

@margin-note{In fact, all of the procedures in this module complete in
approximately constant time except @racketlink[fifo-length]{fifo-length}, whose
performance is proportional to the number of items in the FIFO queue (being
effectively the mutable list version of @racketlink[length]{length}).}

A simple FIFO queue implemented using a mutable list wrapped in a vector whose
elements point to the head and tail of the list to achieve more or less constant
performance when adding or removing items from the queue.

@url["https://github.com/parasaurolophus/fifo"]

Theory of operation, in pseudo-code:

@tabular[#:pad 0.5
(list

    (list (bold (tt "(define fifo (make‑fifo))"))
          (nested (bold (tt "fifo")) " is " (bold (tt "['(),'()]"))))

    (list (bold (tt "(fifo‑push! fifo 'a)"))
          (nested (bold (tt "fifo"))
           " is "
           (bold (tt "[e1, e1]"))
            " where "
            (bold (tt "e1"))
            " is "
            (bold (tt "(mcons 'a '())"))))

    (list (bold (tt "(fifo‑push! fifo 'b)"))
          (nested (bold (tt "fifo") )
                  " is "
                  (bold (tt "[e1, e2]"))
                  " where "
                  (bold (tt "e2"))
                  " is "
                  (bold (tt "(mcons 'b '())"))
                  " and "
                  (bold (tt "e1"))
                  "'s "
                  (bold (tt "mcdr"))
                  " has been updated to "
                  (bold (tt "e2"))))

    (list (bold (tt "(fifo‑push! fifo 'c)"))
          (nested (bold (tt "fifo"))
                  " is "
                  (bold (tt "[e1, e3]"))
                  " where "
                  (bold (tt "e3"))
                  " is "
                  (bold (tt "(mcons 'c '())"))
                  " and "
                  (bold (tt "e2"))
                  "'s "
                  (bold (tt "mcdr"))
                  " has been updated to "
                  (bold (tt "e3"))))

    (list (bold (tt "(fifo‑pop! fifo)"))
          (nested "returns "
                  (bold (tt "'a"))
                  " and "
                  (bold (tt "fifo"))
                  " is "
                  (bold (tt "[e2, e3]"))))

    (list (bold (tt "(fifo‑pop! fifo)"))
          (nested "returns "
                  (bold (tt "'b"))
                  " and "
                  (bold (tt "fifo"))
                  " is "
                  (bold (tt "[e3, e3]"))))

    (list (bold (tt "(fifo‑pop! fifo)"))
          (nested "returns "
                  (bold (tt "'c"))
                  " and "
                  (bold (tt "fifo"))
                  " is "
                  (bold (tt "['(), '()]"))))

    (list (bold (tt "(fifo‑pop! fifo)"))
          (nested "returns "
                  (bold (tt "#<void>"))
                  " and "
                  (bold (tt "fifo"))
                  " is unchanged")))]

@defproc[(make-fifo (elements ... any/c)) vector?]{Return a new FIFO initialized
with the given elements.}

@include-extracted["../main.rkt"]
