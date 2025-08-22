#!/usr/bin/python3

import sys
import os
import subprocess

os.system('echo @5555500 >memory_32.lst')
for i in range(0, 256):
    os.system('openssl rand -hex 32 >>memory_32.lst')