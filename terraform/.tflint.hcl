# tflint: правила плагина terraform (встроен в tflint), пресет recommended.
config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
