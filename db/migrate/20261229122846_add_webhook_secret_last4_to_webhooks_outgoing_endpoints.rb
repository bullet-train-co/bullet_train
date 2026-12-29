# This migration comes from bullet_train-outgoing_webhooks (originally 20261119235959)
# Stores the last 4 characters of each endpoint's webhook secret, so pages and the API can identify a secret
# without revealing it (secrets are shown in full only once). Not unique and never used for lookups.
class AddWebhookSecretLast4ToWebhooksOutgoingEndpoints < ActiveRecord::Migration[7.0]
  def up
    add_column :webhooks_outgoing_endpoints, :webhook_secret_last4, :string, limit: 4

    # Backfill rows whose secret is still plaintext. Encrypted values are JSON objects; the model falls back to
    # the decrypted secret for those, and `bullet_train:outgoing_webhooks:encrypt_webhook_secrets` fills them in.
    execute <<~SQL
      UPDATE webhooks_outgoing_endpoints
      SET webhook_secret_last4 = RIGHT(webhook_secret, 4)
      WHERE webhook_secret_last4 IS NULL AND webhook_secret IS NOT NULL AND webhook_secret NOT LIKE '{%'
    SQL
  end

  def down
    remove_column :webhooks_outgoing_endpoints, :webhook_secret_last4
  end
end
