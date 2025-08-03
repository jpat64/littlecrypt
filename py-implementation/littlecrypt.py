from sys import argv
import pyperclip
import _sequences
import _offsets


"""
LITTLECRYPT:
A condensed encryption/decryption algorithm

Usage:
python littlecrypt.py [options]

Options:
-t          |    the term to encrypt/decrypt (required)
            |       -tf [file_location] for term in a file
-me -md     |    the mode to use. -me to encrypt, -md to decrypt (required)
-c          |    a custom character sequence to use. _sequences.standard by default.
            |       premade sequences are: -cs
-o          |    a custom offset function to use. _offsets.standard by default.
            |       premade functions are: -os
"""

USAGE_MESSAGE = "python littlecrypt.py -t term_to_modify [-me or -md] [-c character_sequence (optional)] [-o offset_function (optional)]"

def check_args(args):
    if '-t' not in args and '-tf' not in args:
        return False
    
    if '-me' not in args and '-md' not in args:
        return False

    return True

def setup_character_sequence(args):
    for sequence in _sequences.lookup.keys():
        if sequence in args:
            return _sequences.lookup[sequence]
    
    if '-c' in args:
        index = args.index("-c")
        if len(args) > index:
            return args[index + 1]
    
    return _sequences.standard

def setup_offset_function(args):
    for func in _offsets.lookup.keys():
        if func in args:
            return _offsets.lookup[func]
        
    if '-o' in args:
        index = args.index('-o')
        if len(args) > index:
            return args[index + 1]
    
    return _offsets.standard

def setup_term(args):
    if '-t' in args:
        index = args.index('-t')
        if len(args) > index:
            return args[index + 1]
        
    if '-tf' in args:
        index = args.index('-tf')
        if len(args) > index:
            location = args[index + 1]
            return open(location, 'r').read()

def _move(char, sequence, dist):
    if char in sequence:
        index = sequence.index(str(char))
        moved = sequence[(index + dist) % len(sequence)]
    else:
        print('could not find [' + char + "] in the sample characters.")
        moved = char
    return moved

def encrypt(term, character_sequence, offset_function):
    length = len(term)
    to_return = ""
    for i in range(len(term)):
        dist = length + offset_function(i)
        new_char = _move(term[i], character_sequence, dist)
        to_return = to_return + new_char
    return to_return

def decrypt(term, character_sequence, offset_function):
    length = len(term)
    to_return = ""
    for i in range(len(term)):
        dist = length + offset_function(i)
        new_char = _move(term[i], character_sequence, -1 * dist)
        to_return = to_return + new_char
    return to_return

def main():
    # initial setup
    valid = check_args(argv)
    if not valid:
        print(USAGE_MESSAGE)
        return

    character_sequence = setup_character_sequence(argv)
    
    offset_function = setup_offset_function(argv)
    
    # True for encrypt, False otherwise
    mode = True if '-me' in argv else False 
    
    term = setup_term(argv)

    if mode:
        encrypted = encrypt(term, character_sequence, offset_function)
        print("term:|"+encrypted+"|")
        pyperclip.copy(encrypted)
        print("copied to clipboard")
    else:
        decrypted = decrypt(term, character_sequence, offset_function)
        print("term:|"+decrypted+"|")
        pyperclip.copy(decrypted)
        print("copied to clipboard")



main()