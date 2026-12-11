return {
  "akinsho/bufferline.nvim",
  event = "VeryLazy",
  opts = {
    options = {
      mode = "tabs",
      always_show_bufferline = true,
      show_close_icon = false,
      custom_filter = function(buf_number, tabs, buffers)
        -- Hide empty buffers/tabs
        return #vim.api.nvim_buf_get_name(buf_number) > 0
      end,
    },
  },
}
