# 1) Bundle the static binary and Leaf templates into a local staging folder
rm -rf /tmp/holiday-tours-dist && mkdir -p /tmp/holiday-tours-dist
cp "$BIN_PATH/HolidayTours" /tmp/holiday-tours-dist/
cp -R Resources /tmp/holiday-tours-dist/Resources

# 2) Copy the bundle to your Linux server (no Swift runtime or Docker required on the host)
rsync -az /tmp/holiday-tours-dist/ user@your-server:/tmp/holiday-tours-dist/

# 3) On the Linux server: install under /opt/holiday-tours and create a data directory
ssh user@your-server '
  sudo useradd --system --home-dir /opt/holiday-tours --shell /usr/sbin/nologin holidaytours 2>/dev/null || true
  sudo mkdir -p /opt/holiday-tours /var/lib/holiday-tours
  sudo rm -rf /opt/holiday-tours/Resources
  sudo mv /tmp/holiday-tours-dist/* /opt/holiday-tours/
  sudo chmod +x /opt/holiday-tours/HolidayTours
  sudo chown -R holidaytours:holidaytours /opt/holiday-tours /var/lib/holiday-tours
'
