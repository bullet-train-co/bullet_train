# This migration comes from bullet_train-outgoing_webhooks (originally 20261119000003)
# Indexes used by delivery history retention. See "Delivery History Retention" in docs/webhooks/outgoing.md.
# - deliveries.created_at and events.created_at: find rows older than the retention period.
# - deliveries.event_id: keep events that still have deliveries (the existing index starts with endpoint_id).
# - deliveries.duplicate_of_id (partial, only marked duplicates): keep deliveries that duplicates point at.
# - delivery_attempts.delivery_id: delete a delivery's attempts. Bullet Train apps already have it.
#
# Built CONCURRENTLY, so writes aren't blocked. Safe to run again after it stops part-way: an index that is
# already valid is skipped, and one that an interrupted build left invalid is rebuilt.
class AddRetentionIndexesToWebhooksOutgoing < ActiveRecord::Migration[7.0]
  disable_ddl_transaction!

  INDEXES = [
    [:webhooks_outgoing_deliveries, :created_at, {}],
    [:webhooks_outgoing_deliveries, :event_id, {}],
    [:webhooks_outgoing_deliveries, :duplicate_of_id, {where: "duplicate_of_id IS NOT NULL"}],
    [:webhooks_outgoing_events, :created_at, {}],
    [:webhooks_outgoing_delivery_attempts, :delivery_id, {}]
  ]

  def up
    INDEXES.each do |table, column, options|
      name = index_name(table, column)
      next if valid_index?(name)

      remove_index table, name: name, algorithm: :concurrently, if_exists: true
      add_index table, column, **options, name: name, algorithm: :concurrently
    end
  end

  # Keeps the delivery_attempts index, which Bullet Train apps had before this migration.
  def down
    INDEXES.each do |table, column, _options|
      next if table == :webhooks_outgoing_delivery_attempts
      remove_index table, name: index_name(table, column), algorithm: :concurrently, if_exists: true
    end
  end

  private

  # IndexDefinition#valid? needs Rails 7.1, so this asks PostgreSQL. nil when the index doesn't exist.
  def valid_index?(name)
    connection.select_value("SELECT indisvalid FROM pg_index WHERE indexrelid = to_regclass(#{connection.quote(name)})")
  end
end
