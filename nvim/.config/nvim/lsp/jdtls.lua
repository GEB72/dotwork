local lombok_jars = vim.fn.glob(vim.env.HOME .. '/.m2/repository/org/projectlombok/lombok/*/lombok-*.jar', false, true)
lombok_jars = vim.tbl_filter(function(jar) return not jar:match('sources') and not jar:match('javadoc') end, lombok_jars)
table.sort(lombok_jars, function(a, b) return vim.version.lt(a:match('lombok%-([%d.]+)%.jar'), b:match('lombok%-([%d.]+)%.jar')) end)
local lombok = lombok_jars[#lombok_jars]

local function java_runtime(home)
  local release = home and io.open(home .. '/release')
  if not release then return end
  local version = release:read('*a'):match('JAVA_VERSION="([^"]+)"')
  release:close()
  local major = version and (version:match('^1%.%d+') or version:match('^%d+'))
  return major and { name = 'JavaSE-' .. major, path = home, default = true }
end

return {
  cmd = function(dispatchers, config)
    local data_dir = vim.fn.stdpath('cache') .. '/jdtls/' .. vim.fs.basename(config.root_dir)
    local cmd = { 'jdtls', '-data', data_dir }
    if lombok then
      table.insert(cmd, '--jvm-arg=-javaagent:' .. lombok)
    end
    local env = vim.env.JDTLS_JAVA_HOME and { JAVA_HOME = vim.env.JDTLS_JAVA_HOME } or nil
    return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir, env = env })
  end,
  filetypes = { 'java' },
  root_markers = { '.git', 'mvnw', 'gradlew', 'pom.xml', 'settings.gradle', 'settings.gradle.kts' },
  workspace_required = true,
  settings = {
    java = {
      configuration = {
        updateBuildConfiguration = 'automatic',
        runtimes = { java_runtime(vim.env.JAVA_HOME) },
        maven = { userSettings = vim.env.MAVEN_SETTINGS },
      },
      import = { maven = { enabled = true }, gradle = { enabled = true } },
      references = { includeDecompiledSources = true },
      completion = { importOrder = { '#', 'java', 'javax', '' }, postfix = { enabled = false } },
    },
  },
}
