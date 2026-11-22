BEGIN { OFS = "\t" }

FNR == NR {
  match($0, /\/nix\/store\/[^\/]+/)
  hasDesktopEntry[substr($0, RSTART, RLENGTH)] = 1
  next
}

$1 !~ /^(\(|tests\.|driversi686Linux\.|minimal-bootstrap\.)/ {
  match($0, /\/nix\/store\/[^\/]+\/bin\//)
  storePath = substr($0, RSTART, RLENGTH - 5)
  binary = substr($0, RSTART + RLENGTH)
  if (binary !~ /^\./) print binary, $1, (storePath in hasDesktopEntry)
}
