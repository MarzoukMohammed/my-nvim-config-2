-- Personal layer on top of kickstart. init.lua stays (almost) stock so it is easy to update;
-- everything that is "mine" lives in lua/marzouk/*.lua and is loaded from here.

---@param repo string
---@return string
function _G.gh(repo) return 'https://github.com/' .. repo end

require 'marzouk.options'
require 'marzouk.keymaps'
require 'marzouk.dashboard'
require 'marzouk.ui'
require 'marzouk.java'
require 'marzouk.run'
require 'marzouk.maven'
