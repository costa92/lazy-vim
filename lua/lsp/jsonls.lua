-- JSON 语言服务器配置
return {
  filetypes = { "json", "jsonc" },
  -- 延迟到 jsonls 真正启动时再加载 schemastore，避免打开非 JSON 文件时加载全量 schema 目录
  before_init = function(_, new_config)
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      new_config.settings = new_config.settings or {}
      new_config.settings.json = new_config.settings.json or {}
      new_config.settings.json.schemas = schemastore.json.schemas()
    end
  end,
  settings = {
    json = {
      validate = { enable = true },
    },
  },
}
