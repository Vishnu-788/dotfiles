local mainMod = "SUPER" -- Sets "Windows" key as main modifier

function formatIPC(module)
   return string.format("qs ipc call %s toggle", module)
end

hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(formatIPC("power-panel")))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(formatIPC("wifi")))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(formatIPC("app-launcher")))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(formatIPC("screenshot")))
hl.bind(mainMod .. " + BACKSPACE", hl.dsp.exec_cmd(formatIPC("screenshot")))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(formatIPC("clipboardHistory")))
