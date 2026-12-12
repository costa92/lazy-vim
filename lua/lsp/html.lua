-- HTML 语言服务器配置
return {
  filetypes = { "html", "htmldjango" },
  settings = {
    css = {
      validate = true,
      lint = {
        validProperties = {}, -- 避免 vscode-css-languageservice 校验内嵌 <style> 时读取 null.validProperties 崩溃
      },
    },
    html = {
      validate = {
        scripts = true,
        styles = true,
      },
    },
  },
}
