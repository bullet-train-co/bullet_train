# This migration comes from bullet_train-outgoing_webhooks (originally 20261120000001)
# Keeps the previous webhook secret for an overlap window after rotation, and records who rotated it and when.
# Additive only: older code ignores these columns.
class AddSecretRotationToWebhooksOutgoingEndpoints < ActiveRecord::Migration[7.0]
  def change
    add_column :webhooks_outgoing_endpoints, :previous_webhook_secret, :string
    add_column :webhooks_outgoing_endpoints, :previous_webhook_secret_expires_at, :datetime
    add_column :webhooks_outgoing_endpoints, :webhook_secret_rotated_at, :datetime
    add_column :webhooks_outgoing_endpoints, :webhook_secret_rotated_by_id, :bigint
  end
end
