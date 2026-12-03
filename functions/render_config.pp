# @summary Renders consul configuration data as JSON or HCL.
#
# JSON output is key-sorted via `consul::sorted_json`. HCL output is generated
# by `hcl::to_hcl`, which preserves key order and is always human readable, so
# `pretty` and `indent` only apply to JSON.
#
# If `data` is Sensitive, the result is Sensitive as well.
#
# @param data The configuration to render.
# @param format The output format, `json` or `hcl`.
# @param pretty Whether to pretty print JSON output.
# @param indent The indentation width for pretty printed JSON output.
#
# @return [Variant[String, Sensitive[String]]] The rendered configuration.
#
# @example Render a service definition as HCL
#   consul::render_config({ 'service' => { 'name' => 'web', 'port' => 80 } }, 'hcl')
#
function consul::render_config(
  Variant[Hash, Sensitive[Hash]] $data,
  Enum['json', 'hcl']            $format,
  Boolean                        $pretty = false,
  Integer                        $indent = 4,
) >> Variant[String, Sensitive[String]] {
  case $format {
    'hcl': {
      # Keys whose values are free-form maps in Consul's configuration. They are
      # rendered as `key = { ... }` rather than as blocks.
      hcl::to_hcl($data, {
        'maps' => ['node_meta', 'meta', 'tagged_addresses', 'header', 'config'],
      })
    }
    default: {
      $data ? {
        Sensitive => Sensitive(consul::sorted_json($data.unwrap, $pretty, $indent)),
        default   => consul::sorted_json($data, $pretty, $indent),
      }
    }
  }
}
