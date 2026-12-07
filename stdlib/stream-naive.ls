(defn memo-lambda (lam)
  (def result 42)
  (def evaluated? false)
  (lambda () (cond evaluated? result
    (do
      (set! result (lam))
      (set! evaluated? true)
      result))))

; (defracro s-cons (a b) (list a (memo-lambda (lambda () b))))
(defmacro s-cons (a b) (list list a (list memo-lambda (list lambda nil b))))
(def s-car car)
(defn s-cdr (l) ((car (cdr l))))

(def ones (s-cons 1 ones))

(defn s-take (n s)
  (cond
    (<= n 0) nil
    (cons (s-car s) (s-take (- n 1) (s-cdr s)))))

(defn s-map (f s) (s-cons (f (s-car s)) (s-map f (s-cdr s))))

(defn s-zipwith (f a b)
  (s-cons (f (s-car a) (s-car b)) (s-zipwith f (s-cdr a) (s-cdr b))))

(defn int-from (n) (s-cons n (int-from (+ n 1))))
(def nats (int-from 1))

(defn fib (a b) (s-cons a (fib b (+ a b))))
(def fibs1 (fib 0 1))

(def fibs2 (s-cons 0 (s-cons 1 (s-zipwith + fibs2 (s-cdr fibs2)))))

(defn s-scale (x s) (s-map (lambda (e) (* e x)) s))
(defn s-merge (a b)
  (cond
    (< (s-car a) (s-car b)) (s-cons (s-car a) (s-merge (s-cdr a) b))
    (> (s-car a) (s-car b)) (s-cons (s-car b) (s-merge a (s-cdr b)))
    (s-cons (s-car a) (s-merge (s-cdr a) (s-cdr b)))))

(def ham (s-cons 1 (s-merge (s-scale 2 ham) (s-merge (s-scale 3 ham) (s-scale 5 ham)))))

(defn s-filter (f s)
  (cond
    (f (s-car s)) (s-cons (s-car s) (s-filter f (s-cdr s)))
    (s-filter f (s-cdr s))))

(def primes-bert (s-cons 2 (s-filter prime? (int-from 3))))
(defn prime? (n)
  (defn iter (s)
    (cond
      (< n (* (s-car s) (s-car s))) true
      (= 0 (% n (s-car s))) false
      (iter (s-cdr s))))

  (iter primes-bert))
