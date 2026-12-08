; Copyright (c) 2026 Kirk Rader

#lang scribble/manual
@require[@scribble-math
         @for-label[fifo
                    racket/base]]

@title[#:style (with-html5 manual-doc-style)]{fifo}
@author{parasaurolophus}

@defmodule[fifo]

A simple FIFO queue implemented using a mutable list wrapped in a vector.

@url["https://github.com/parasaurolophus/fifo"]

@section[#:tag "overview"]{Overview}

@margin-note{In fact, all of the procedures in this module complete in
 approximately constant time except @racketlink[fifo-length]{fifo-length}, whose
 performance is proportional to the number of items in the FIFO queue (being
 effectively the mutable list version of @racketlink[length]{length}).}

This library represents a FIFO queue using a mutable list (i.e. a
@racketlink[list]{list}-like structure made from @racketlink[mcons]{mcons}
cells) wrapped in a @racketlink[vector]{vector}. Specifically, a
@racketlink[vector]{vector} returned by @racketlink[make-fifo]{make-fifo} has
two elements. The first element refers to the first @racketlink[mcons]{mcons}
cell in the queue or @tt{'()} if the queue is empty. The second element refers
to the last @racketlink[mcons]{mcons} cell in the queue or @tt{'()} if the queue
is empty. Thus allows adding and removing items from the queue to consume
more-or-less constant time. ("More-or-less" because there are slightly different
amounts of overhead when a queue is empty or becomes empty compared to the same
operations when the queue is and remains non-empty. And, of course, any
operation that allocates heap memory in a run-time system with a garbage
collector is intrinsically subject to a variable amount of overhead at run
time.)

For example:

@tabular[#:pad 0.5
 (list

  (list (bold "Operation") (bold "Outcome"))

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

As noted in the last line of the preceding table,
@racketlink[fifo-pop!]{fifo-pop!} returns @void-const rather than signaling an
error when the given queue is empty. This is deliberate (see
@secref["rationale"]).

@section[#:tag "api"]{API}

@defproc[(make-fifo [element any/c] ...) vector?]{
 Return a new FIFO initialized with the given elements.
}

@defproc[(fifo-empty? [fifo vector?]) boolean?]{
 Return @racket[#t] if the given FIFO contains no elements, @racket[#f]
 otherwise.
}

@defproc[(fifo-length [fifo vector?]) integer?]{
 Return the number of elements in the given FIFO.
}

@defproc[(fifo-pop! [fifo vector?]) any]{
 Remove and return the next element from the given FIFO.
}

@defproc[(fifo-push! [fifo vector?] [element any/c]) void?]{
 Append the given element to the given FIFO.
}

@section[#:tag "rationale"]{Rationale}

An empty queue is not broken, it is just empty. It is therefore not an error nor
an exceptional condition that an empty queue yields nothing. More practically
and generally, raising errors or throwing exceptions should be the exception
(pun intended), not the rule since they generally increase design complexity and
runtime overhead to no good purpose.

In particular, you will almost always need to perform some kind of sanity
checking on the result of any operation like @racketlink[fifo-pop!]{fifo-pop!}.
This makes sanity checking the queue for non-emptiness beforehand redundant.
Further, if operations like @racketlink[fifo-pop!]{fifo-pop!} cause exceptions
as a matter of course, your program will have to employ a lot of exception
handling and stack-winding protections that come with noticeable effects on
performance.

This does mean that there is no way to distinguish
@racketlink[fifo-pop!]{fifo-pop!} returning @void-const because @void-const
was the next item in the queue from it doing so because the queue was empty.
Laying aside philosophical questions as to how much sense it makes to enqueue
nothingness (that would just lead to questions about how sensible the whole
concept of @void-const as a first-class object is to staqrt with) there are two
choices:

1. Disallow pushing @void-const

2. Leave it up to the caller to work around any ambiguities if they are going
to rely on metaphysically questionable data types to start with.

I have chosen the latter so as to impose the fewest necessary constraints on
this library. That is the primary reason that I included the otherwise mostly
useless (and inefficient) @racketlink[fifo-length]{fifo-length} operation.

In case you believe, even after reading all of the preceding, that operations
like @racketlink[fifo-pop!]{fifo-pop!} should signal exceptions for ordinary
conditions like being empty, consider the
@hyperlink["https://en.wikipedia.org/wiki/IEEE_754"]{IEEE 754} specification for
floating-point numbers in digital computing devices. From time immemorial it has
been an explicit design goal for that most fundamental framework to make it
unneccessary ever to throw exceptions due to "invalid" mathematical operations.
It does so at the cost of including some semantic oddities such as treating
positive and negative 0 as distinct numeric values as well as including positive
and negative ∞ as numeric values. It even includes a representation of "Not a
Number" (usually referred to as @tt{NaN}) as a "numeric" value.

For example, while the specification @emph{allows} an implementation to handle
division by 0 by raising an exception, it includes infinite quantities as
possible outcomes of arithmetic operations exactly because @${\frac x 0 =
 \infty} where @${x \ne 0} because

@$${\lim_{x \to 0} \left( \frac r x \right) = \infty}

is simply the algebraic inverse of

@$${\lim_{x \to \infty} \left( \frac r x \right) = 0}

I.e. that @${| \frac r x |} grows indefinitely smaller as @${|x|} increases is
equivalent to saying that @${| \frac r x |} grows indefinitely larger as @${|x|}
decreases.

Further, standard rules of sign agreement lead to the inclusion both of positive
and negative 0 and ∞. Even so, there remain a few "you just can't do that"
situations. For example, while the preceding formulas show that division by 0
should produce infinite results, the standard rule that dividing any number by
itself produces 1 results in a contradiction. So for special cases like
@${\frac {\pm 0} {\pm 0}} the floating-point specification defines @tt{NaN} to
allow calculations always to complete, signaling errors by way of distinguished
return values.

Following those design guidelines generally produces libraries that behave more
consistently and result in more efficient programs than relying on callers to
deal with lexically disjoint, non-sequential flows-of-control for no better
reason than a reluctance to check a return value from a function.
