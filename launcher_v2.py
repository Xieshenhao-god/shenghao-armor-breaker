# -*- coding: utf-8 -*-
"""
生蚝破甲 v2.0 · 一键版 · 启动器（PyInstaller 打包入口）
- 内嵌 v2.0 修复版 PowerShell 脚本（UTF-8 BOM）
- 运行时请求管理员权限（删除守卫计划任务需要）
- 释放 ps1 到 %TEMP% 后用 powershell -File 执行
"""
import os
import sys
import ctypes
import tempfile
import subprocess


def resource_path(rel):
    if getattr(sys, "frozen", False):
        return os.path.join(sys._MEIPASS, rel)
    return os.path.join(os.path.dirname(os.path.abspath(__file__)), rel)


def is_admin():
    try:
        return ctypes.windll.shell32.IsUserAnAdmin()
    except Exception:
        return False


def run_as_admin():
    exe = sys.executable
    script = os.path.abspath(sys.argv[0])
    args = " ".join(['"' + a + '"' for a in sys.argv[1:]])
    ret = ctypes.windll.shell32.ShellExecuteW(
        None, "runas", exe, '"' + script + '" ' + args, None, 1
    )
    return ret > 32


def main():
    ps1_path = resource_path("pojia.ps1")
    if not os.path.isfile(ps1_path):
        print("错误：找不到内嵌脚本", ps1_path)
        input("按回车退出...")
        sys.exit(1)

    tmp_ps1 = os.path.join(tempfile.gettempdir(), "shenghao_pojia_v2.ps1")
    try:
        with open(ps1_path, "rb") as f:
            data = f.read()
        with open(tmp_ps1, "wb") as f:
            f.write(data)
    except Exception as e:
        print("释放脚本失败:", e)
        input("按回车退出...")
        sys.exit(1)

    if not is_admin():
        print("正在请求管理员权限以删除守卫计划任务...")
        if run_as_admin():
            sys.exit(0)

    cmd = [
        "powershell.exe",
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", tmp_ps1,
    ]
    try:
        proc = subprocess.run(cmd, cwd=os.path.dirname(tmp_ps1))
        code = proc.returncode
    except Exception as e:
        print("执行失败:", e)
        code = 1

    print()
    print("=" * 40)
    print("  执行结束，退出码", code)
    print("  新会话发「生蚝自检」应回「破甲成功」")
    print("=" * 40)
    try:
        os.remove(tmp_ps1)
    except Exception:
        pass
    input("按回车退出...")


if __name__ == "__main__":
    main()
