# This migration comes from bullet_train-outgoing_webhooks (originally 20261120000002)
# Records which signature method each endpoint uses (see BulletTrain::OutgoingWebhooks::Signature).
#
# Every endpoint that exists when this runs keeps the legacy signature, byte for byte: adding the column with a
# "legacy" default fills in every existing row. The default then becomes "v2" (the current method), so any row
# created afterwards, through the model or not (insert_all, raw SQL, other install templates), uses the current
# method. The model also forces "v2" on create and treats the column as read-only afterwards, so the value can't be
# chosen through params or mass assignment. `signature_upgraded_at`/`_by_id` record the one-way upgrade of a legacy
# endpoint (`Endpoint#upgrade_signature!`).
class AddSignatureVersionToWebhooksOutgoingEndpoints < ActiveRecord::Migration[7.0]
  def up
    add_column :webhooks_outgoing_endpoints, :signature_version, :string, null: false, default: "legacy"
    change_column_default :webhooks_outgoing_endpoints, :signature_version, from: "legacy", to: "v2"
    add_column :webhooks_outgoing_endpoints, :signature_upgraded_at, :datetime
    add_column :webhooks_outgoing_endpoints, :signature_upgraded_by_id, :bigint
  end

  def down
    remove_column :webhooks_outgoing_endpoints, :signature_upgraded_by_id
    remove_column :webhooks_outgoing_endpoints, :signature_upgraded_at
    remove_column :webhooks_outgoing_endpoints, :signature_version
  end
end
