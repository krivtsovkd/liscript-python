def compose(a, b):
    return lambda x: b(a(x))

f = lambda x: x + 1
g = lambda x: x * 10
# f = compose(f, g)
f = lambda x: g(f(x))

x = 1
x = x + 1
