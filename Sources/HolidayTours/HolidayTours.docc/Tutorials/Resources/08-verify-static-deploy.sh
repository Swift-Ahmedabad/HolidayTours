# On the Linux server: enable and start the systemd service
sudo systemctl daemon-reload
sudo systemctl enable --now holiday-tours
sudo systemctl status holiday-tours

# Tail logs from journald
sudo journalctl -u holiday-tours -f

# From your machine: verify JSON API, Leaf HTML, and authenticated POST
curl -i http://your-server:8080/countries
curl -i http://your-server:8080/
curl -i -X POST http://your-server:8080/countries \
  -H "Authorization: Bearer secret" \
  -H "Content-Type: application/json" \
  -d '{"name":"Spain","isoCode":"ES"}'
