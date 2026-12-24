# Changelog

## Unreleased

- Read, resolve, change, compare and write addresses as the URL Standard says,
  with its validation errors by name.
- Read and write domains, IPv4 and IPv6 addresses and opaque hosts.
- Write international host names in ASCII and back: UTS #46 and Punycode, with
  Unicode 18.0.0.
- Percent-encode with every set of the standard, and write a query in the
  encodings of the Encoding Standard.
- Read and write the query as a list, and forms in
  `application/x-www-form-urlencoded`.
- Go to a `ZnUrl` and back.
- Show the parts of an address in the inspector.
- Match addresses with the patterns of the URL Pattern Standard, and read their
  parts by name. The group `Pattern` has them, and is not loaded by default.
- Evaluate the regular expressions of these patterns as ECMAScript does with the
  flag `v`, in a time that is bounded.
- Say in words, and in the inspector, why an address does not match a pattern.
