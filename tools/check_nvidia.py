import subprocess
import sys

def run(cmd):
    try:
        out = subprocess.getoutput(cmd)
    except Exception as e:
        out = str(e)
    print('---CMD_START---')
    print(cmd)
    print('---OUTPUT_START---')
    print(out)
    print('---OUTPUT_END---')

run('nvidia-smi --query-gpu=index,uuid --format=csv,noheader')
run('nvidia-smi --query-compute-apps=pid,process_name,used_memory,gpu_uuid --format=csv,noheader')
