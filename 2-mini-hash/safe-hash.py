#!/usr/bin/env python3

import secrets
import hashlib

PWD_LGT = 11
NO_PASS = 10

def generate_random_number_string():
    return ''.join(secrets.choice("0123456789") for X in range(PWD_LGT))

def md5_hash(text):
    return hashlib.md5(text.encode()).hexdigest()

def main():
    for i in range(NO_PASS):
        password = generate_random_number_string()
        print(md5_hash(password))

if __name__ == "__main__":
    main()