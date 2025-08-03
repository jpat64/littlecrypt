from math import factorial

def standard(index):
    return index

def fact(index):
    return factorial(index)

def fib(index):
    if index in [0, 1]: return 1
    return index + fib(index - 1)

lookup = {
    "-os": standard,
    "-o!": fact,
    "-of": fib
}