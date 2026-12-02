local signs_ns = vim.api.nvim_create_namespace('git_signs')
local blame_ns = vim.api.nvim_create_namespace('git_blame')
local group = vim.api.nvim_create_augroup('git', {})

local function file_of(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype ~= '' or file == '' or not vim.uv.fs_stat(vim.fs.dirname(file)) then return end
  return file
end

local function buf_text(buf)
  return table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), '\n') .. '\n'
end

local function git(buf, file, args, stdin, on_done)
  vim.system(vim.list_extend({ 'git' }, args), { cwd = vim.fs.dirname(file), text = true, stdin = stdin }, function(res)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(buf) then on_done(res) end
    end)
  end)
end

-- Change Signs
local function sign(buf, line, text, hl)
  vim.api.nvim_buf_set_extmark(buf, signs_ns, line - 1, 0, { sign_text = text, sign_hl_group = hl })
end

local function update_signs(buf)
  vim.api.nvim_buf_clear_namespace(buf, signs_ns, 0, -1)
  local base = vim.b[buf].git_base
  if not base then return end
  for _, hunk in ipairs(vim.text.diff(base, buf_text(buf), { result_type = 'indices' })) do
    local _, old_count, start, count = unpack(hunk)
    if count == 0 then
      sign(buf, math.max(start, 1), start == 0 and '▔' or '▁', 'Removed')
    else
      for line = start, start + count - 1 do
        sign(buf, line, '┃', old_count == 0 and 'Added' or 'Changed')
      end
    end
  end
end

local function fetch_base(buf)
  local file = file_of(buf)
  if not file then return end
  local seq = (vim.b[buf].git_seq or 0) + 1
  vim.b[buf].git_seq = seq
  git(buf, file, { 'show', 'HEAD:./' .. vim.fs.basename(file) }, nil, function(res)
    if vim.b[buf].git_seq ~= seq then return end
    vim.b[buf].git_base = res.code == 0 and res.stdout or nil
    update_signs(buf)
  end)
end

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufEnter', 'BufWritePost', 'FocusGained', 'ShellCmdPost' }, {
  group = group,
  callback = function(args) fetch_base(args.buf) end,
})
vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI' }, {
  group = group,
  callback = function(args) update_signs(args.buf) end,
})

-- Inline Blame
local function ago(time)
  local seconds = os.time() - time
  for _, unit in ipairs({ { 31536000, 'year' }, { 2592000, 'month' }, { 86400, 'day' }, { 3600, 'hour' }, { 60, 'minute' } }) do
    if seconds >= unit[1] then
      local n = math.floor(seconds / unit[1])
      return ('%d %s%s ago'):format(n, unit[2], n > 1 and 's' or '')
    end
  end
  return 'just now'
end

local function selected_lines()
  if not vim.fn.mode():match('^[vV\22]') then return end
  local cursor, other = vim.fn.line('.'), vim.fn.line('v')
  return math.min(cursor, other), math.max(cursor, other)
end

local function describe(entry)
  if entry.sha:match('^0+$') then return 'Not committed yet' end
  return ('%s, %s · %s'):format(entry.author, ago(entry.time), entry.summary)
end

local function blame(buf)
  local file = file_of(buf)
  if not file then return end
  local first, last = selected_lines()
  if not first then return end
  local tick = vim.b[buf].changedtick
  local args = { 'blame', '--line-porcelain', '--contents', '-', '-L', first .. ',' .. last, '--', vim.fs.basename(file) }
  git(buf, file, args, buf_text(buf), function(res)
    local now_first, now_last = selected_lines()
    local stale = vim.b[buf].changedtick ~= tick or vim.api.nvim_get_current_buf() ~= buf
      or now_first ~= first or now_last ~= last
    if res.code ~= 0 or stale then return end
    vim.api.nvim_buf_clear_namespace(buf, blame_ns, 0, -1)
    local entry
    for line in vim.gsplit(res.stdout, '\n', { plain = true }) do
      local sha, final = line:match('^(%x+) %d+ (%d+)')
      if sha and not entry then
        entry = { sha = sha, line = tonumber(final) }
      elseif entry and line:sub(1, 1) == '\t' then
        vim.api.nvim_buf_set_extmark(buf, blame_ns, entry.line - 1, 0, { virt_text = { { '    ' .. describe(entry), 'Comment' } } })
        entry = nil
      elseif entry then
        local key, value = line:match('^(%S+) (.*)$')
        if key == 'author' then entry.author = value end
        if key == 'author-time' then entry.time = tonumber(value) end
        if key == 'summary' then entry.summary = value end
      end
    end
  end)
end

local function clear_blame(buf) vim.api.nvim_buf_clear_namespace(buf, blame_ns, 0, -1) end

local timer = assert(vim.uv.new_timer())

local function schedule_blame()
  timer:stop()
  if not vim.g.git_blame or not selected_lines() then return end
  timer:start(vim.o.updatetime, 0, vim.schedule_wrap(function() blame(vim.api.nvim_get_current_buf()) end))
end

vim.api.nvim_create_user_command('Blame', function()
  vim.g.git_blame = not vim.g.git_blame
  vim.notify('Blame in Visual mode ' .. (vim.g.git_blame and 'on' or 'off'))
end, { desc = 'Toggle git blame in Visual mode' })

vim.api.nvim_create_autocmd({ 'CursorMoved', 'ModeChanged', 'BufLeave' }, {
  group = group,
  callback = function(args)
    clear_blame(args.buf)
    schedule_blame()
  end,
})
