module PagesHelper
  def qr_code_svg(url)
    qrcode = RQRCode::QRCode.new(url)

    qrcode.as_svg(
      module_size: 6,
      use_path: true,
      viewbox: true,
      color: "25483E",
      shape_rendering: "crispEdges"
    ).html_safe
  end
end
