#!/bin/bash

export HF_HOME=huggingface
export PYTHONUTF8=1

# 使用虚拟环境中的python
if [ -f "venv/bin/python" ]; then
    venv/bin/python gui.py "$@"
else
    echo "虚拟环境不存在，请先运行 install.bash"
    exit 1
fi

