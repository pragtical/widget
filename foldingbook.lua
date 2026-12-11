--
-- FoldingBook Widget.
-- @copyright Jefferson Gonzalez
-- @license MIT
--

local core = require "core"
local style = require "core.style"
local command = require "core.command"
local keymap = require "core.keymap"
local Widget = require "widget"
local Button = require "widget.button"

---Represents a foldingbook pane
---@class widget.foldingbook.pane
---@field public name string
---@field public tab widget.button
---@field public container widget
---@field public expanded boolean
local FoldingBookPane = {}

---@class widget.foldingbook : widget
---@overload fun(parent:widget?):widget.foldingbook
---@field public panes widget.foldingbook.pane[]
---@field public padding {left:number, right:number} Content insets in logical pixels
local FoldingBook = Widget:extend()

---FoldingBook constructor
---@param parent widget
function FoldingBook:new(parent)
  FoldingBook.super.new(self, parent)
  self.type_name = "widget.foldingbook"
  self.panes = {}
  self.padding = { left = style.padding.x / SCALE, right = style.padding.x / SCALE }
  self.scrollable = true
end

---@param pane widget.foldingbook.pane
function FoldingBook:on_tab_click(pane)
  self:toggle_pane(pane.name)
end

---Adds a new pane to the foldingbook and returns a container widget where
---you can add more child elements.
---@param name string
---@param label string
---@return widget container
function FoldingBook:add_pane(name, label)
  ---@type widget.button
  local tab = Button(self, label)
  tab.border.width = 0
  tab:toggle_expand(true)
  tab:set_icon("+")

  if #self.panes > 0 then
    if self.panes[#self.panes].expanded then
      tab:set_position(0, self.panes[#self.panes].container:get_bottom() + 2)
    else
      tab:set_position(0, self.panes[#self.panes].tab:get_bottom() + 2)
    end
  else
    tab:set_position(0, 10)
  end

  local container = Widget(self)
  container:set_position(0, tab:get_bottom() + 4)
  container:set_size(self:get_width(), 0)

  local pane = {
    name = name,
    tab = tab,
    container = container,
    expanded = false
  }

  tab.on_click = function()
    self:on_tab_click(pane)
  end

  table.insert(self.panes, pane)

  return container
end

---@param name string
---@return widget.foldingbook.pane | nil
function FoldingBook:get_pane(name)
  for _, pane in pairs(self.panes) do
    if pane.name == name then
      return pane
    end
  end
  return nil
end

---Delete a pane and all its childs from the folding book.
---@param name string
---@return boolean deleted
function FoldingBook:delete_pane(name)
  for idx, pane in ipairs(self.panes) do
    if pane.name == name then
      self:remove_child(pane.tab)
      self:remove_child(pane.container)
      table.remove(self.panes, idx)
      return true
    end
  end
  return false
end

---Activates the given pane
---@param name string
---@param visible boolean | nil
function FoldingBook:toggle_pane(name, visible)
  local pane = self:get_pane(name)
  if pane then
    local focused = Widget.get_focused()
    local collapsing = visible == false or visible == nil and pane.expanded
    if collapsing and focused and pane.container:owns_view(focused) then
      pane.tab:set_focus()
    end
    if type(visible) == "boolean" then
      pane.expanded = visible
    else
      pane.expanded = not pane.expanded
    end
  end
end

---Change the tab label of the given pane.
---@param name string
---@param label string
function FoldingBook:set_pane_label(name, label)
  local pane = self:get_pane(name)
  if pane then
    pane.tab:set_label(label)
    return true
  end
  return false
end

---Set or remove the icon for the given pane.
---@param name string
---@param icon string
---@param color? renderer.color|nil
---@param hover_color? renderer.color|nil
function FoldingBook:set_pane_icon(name, icon, color, hover_color)
  local pane = self:get_pane(name)
  if pane then
    pane.tab:set_icon(icon, color, hover_color)
    return true
  end
  return false
end

---Recalculate the position of the elements on resizing or position changes.
function FoldingBook:update()
  if not FoldingBook.super.update(self) then return false end

  local left, right = self.padding.left * SCALE, self.padding.right * SCALE
  local content_width = math.max(0, self.size.x - left - right)

  ---@type widget.foldingbook.pane
  local prev_pane = nil

  for _, pane in ipairs(self.panes) do
    local tx, ty = left, 10
    local cx, cy = left, 0
    local cw, ch = 0, 0

    if prev_pane then
      if prev_pane and prev_pane.container:is_visible() then
        ty = prev_pane.container:get_bottom() + 2
      else
        ty = prev_pane.tab:get_bottom() + 2
      end
    end

    pane.tab:set_position(tx, ty)

    cy = pane.tab:get_bottom() + 4
    cw = content_width
    if #pane.container.childs > 0 then
      ch = pane.container:get_real_height() + 10
    end

    local tab_width = pane.tab:get_width()
    if tab_width ~= cw then
      pane.tab:set_size(cw)
    end
    if pane.container:get_width() ~= cw then
      pane.container:set_size(cw)
    end
    pane.container:set_position(cx, cy)

    pane.container.border.color = style.divider

    if pane.expanded and not pane.container.animating then
      if not pane.container.visible then
        pane.container:show_animated(true, false, {
          -- since some widgets can alter width and height while animating we
          -- keep the target height in sync with actual container height
          on_step = function (target, name, value, animation)
            local th = pane.container:get_real_height() + 10
            animation.properties[name] = th
          end,
          on_complete = function()
            pane.container.animating = false
          end
        })
        pane.tab:set_icon("-")
        pane.container.animating = true
      elseif ch > 0 and not pane.container.animating then
        pane.container:set_size(nil, ch)
      end
    elseif not pane.container.first_hide then
      pane.tab:set_icon("+")
      pane.container:set_size(nil, ch)
      pane.container:hide()
      pane.container.first_hide = true
    elseif pane.container.visible and not pane.container.animating then
      pane.tab:set_icon("+")
      pane.container.animating = true
      pane.container:hide_animated(true, false, {
        on_complete = function()
          pane.container.animating = false
        end
      })
    end

    prev_pane = pane
  end

  return true
end

---Draw section separators inside the viewport before painting the scrollbars.
function FoldingBook:draw_scrollbar()
  core.push_clip_rect(self.position.x, self.position.y, self.size.x, self.size.y)
  for _, pane in ipairs(self.panes) do
    local x = pane.tab.position.x
    local y = pane.tab.position.y + pane.tab:get_height()
    local w = pane.tab:get_width()
    renderer.draw_rect(x, y, w, 2, style.selection)
  end

  core.pop_clip_rect()
  FoldingBook.super.draw_scrollbar(self)
end


---Visit headers followed by the contents of expanded panes.
---@return widget[] children
function FoldingBook:get_focus_children()
  local children = {}
  for _, pane in ipairs(self.panes) do
    if pane.tab.visible then
      children[#children + 1] = pane.tab
      if pane.expanded then children[#children + 1] = pane.container end
    end
  end
  return children
end

command.add(function()
  local tab = Widget.get_focused()
  local book = tab and tab.parent
  if book and book:extends(FoldingBook) then
    for _, pane in ipairs(book.panes) do
      if pane.tab == tab then return true, book, pane end
    end
  end
  return false
end, {
  ["widget:foldingbook-expand"] = function(book, pane) book:toggle_pane(pane.name, true) end,
  ["widget:foldingbook-collapse"] = function(book, pane) book:toggle_pane(pane.name, false) end
})

keymap.add {
  ["right"] = "widget:foldingbook-expand",
  ["left"] = "widget:foldingbook-collapse"
}

return FoldingBook
