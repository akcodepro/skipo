module ApplicationHelper
  def iphone_install_steps
    [
      { icon: "fa-solid fa-bars", label: "Menu" },
      { icon: "fa-solid fa-arrow-up-from-bracket", label: "Share" },
      { icon: "fa-solid fa-chevron-down", label: "View More" },
      { icon: "fa-regular fa-square-plus", label: "Add to Home Screen" },
      { icon: nil, label: "Add (top right)" }
    ]
  end

  def android_install_steps
    [
      { icon: "fa-solid fa-ellipsis-vertical", label: "Menu" },
      { icon: "fa-solid fa-download", label: "Install app / Add to Home screen" },
      { icon: nil, label: "Install" }
    ]
  end
end
