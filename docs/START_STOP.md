# 启动/停止 WebUI 快速说明

概述：本项目在桌面提供 `start_webui.bat` 和 `stop_webui.bat` 两个脚本，用于启动和停止 WebUI（使用仓库自带 `runtime\python.exe`）。

文件位置（示例）：
- 启动脚本（桌面）：C:\Users\98043\Desktop\仿声\start_webui.bat
- 停止脚本（桌面）：C:\Users\98043\Desktop\仿声\stop_webui.bat
- PID 文件：%USERPROFILE%\Desktop\webui.pid
- 日志文件：%USERPROFILE%\Desktop\webui.log 和 %USERPROFILE%\Desktop\webui.log.err

启动（在资源管理器双击或 CMD 中运行）：

```powershell
C:\Users\98043\Desktop\仿声\start_webui.bat
```

脚本会调用仓库内 `tools\start_webui_launcher.ps1`，并把实际监听的进程 PID 写入桌面 `webui.pid`，日志保存到桌面 `webui.log`。

停止：

```powershell
C:\Users\98043\Desktop\仿声\stop_webui.bat
```

增强停止脚本会：读取 PID 文件并杀掉对应 PID；查找监听端口 9874 的进程并杀掉；查找命令行包含 `webui.py` 的进程并杀掉。

故障排查：
- 无法启动或端口被占用：先 `type "%USERPROFILE%\Desktop\webui.pid"`，然后 `tasklist /FI "PID eq <PID>" /V` 查看；或 `netstat -ano | findstr :9874` 查监听 PID。 
- 日志查看：`type "%USERPROFILE%\Desktop\webui.log"`，错误输出在 `webui.log.err`。

注意：批处理/PowerShell 在含有中文路径和不同系统 Python 时可能出现编码或路径解析问题。已在仓库中加入 `tools\start_webui_launcher.ps1` 作为可靠启动器（使用仓库 runtime\python.exe 并写 PID/log）。
