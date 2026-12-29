# This migration comes from bullet_train-outgoing_webhooks (originally 20261228000001)
# Marks the attempts made by a manual redelivery, so they don't use up a delivery's automatic attempts.
# See "Manual Redelivery" in docs/webhooks/outgoing.md. Every existing attempt counts as automatic.
class AddManualToWebhooksOutgoingDeliveryAttempts < ActiveRecord::Migration[7.0]
  def change
    add_column :webhooks_outgoing_delivery_attempts, :manual, :boolean, default: false, null: false
  end
end
