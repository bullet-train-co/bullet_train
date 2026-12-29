# This migration comes from bullet_train-outgoing_webhooks (originally 20261119000001)
# Step 1 of the delivery deduplication upgrade. See "Delivery Deduplication" in docs/webhooks/outgoing.md.
# Legacy duplicate deliveries are marked by pointing `duplicate_of_id` at the delivery that is kept,
# so no history is deleted.
class AddDuplicateOfIdToWebhooksOutgoingDeliveries < ActiveRecord::Migration[7.0]
  def change
    add_column :webhooks_outgoing_deliveries, :duplicate_of_id, :bigint
  end
end
