variable "msk_replicators" {
  description = <<EOT
Map of msk_replicators, attributes below
Required:
    - replicator_name
    - service_execution_role_arn
    - kafka_cluster (block):
        - amazon_msk_cluster (optional, block):
            - msk_cluster_arn (required)
        - apache_kafka_cluster (optional, block):
            - apache_kafka_cluster_id (required)
            - bootstrap_broker_string (required)
        - client_authentication (optional, block):
            - mtls (optional, block):
                - secret_arn (required)
            - sasl_scram (optional, block):
                - mechanism (required)
                - secret_arn (required)
        - encryption_in_transit (optional, block):
            - root_ca_certificate (required)
        - vpc_config (optional, block):
            - security_groups_ids (optional)
            - subnet_ids (required)
    - replication_info_list (block):
        - consumer_group_replication (required, block):
            - consumer_group_offset_sync_mode (optional)
            - consumer_groups_to_exclude (optional)
            - consumer_groups_to_replicate (required)
            - detect_and_copy_new_consumer_groups (optional)
            - synchronise_consumer_group_offsets (optional)
        - source_kafka_cluster_arn (optional)
        - source_kafka_cluster_id (optional)
        - target_compression_type (required)
        - target_kafka_cluster_arn (optional)
        - target_kafka_cluster_id (optional)
        - topic_replication (required, block):
            - copy_access_control_lists_for_topics (optional)
            - copy_topic_configurations (optional)
            - detect_and_copy_new_topics (optional)
            - starting_position (optional, block):
                - type (optional)
            - topic_name_configuration (optional, block):
                - type (optional)
            - topics_to_exclude (optional)
            - topics_to_replicate (required)
Optional:
    - description
    - region
    - tags
    - tags_all
    - log_delivery (block):
        - replicator_log_delivery (optional, block):
            - cloudwatch_logs (optional, block):
                - enabled (required)
                - log_group (optional)
            - firehose (optional, block):
                - delivery_stream (optional)
                - enabled (required)
            - s3 (optional, block):
                - bucket (optional)
                - enabled (required)
                - prefix (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - update (optional)
EOT

  type = map(object({
    replicator_name            = string
    service_execution_role_arn = string
    description                = optional(string)
    region                     = optional(string)
    tags                       = optional(map(string))
    tags_all                   = optional(map(string))
    kafka_cluster = list(object({
      amazon_msk_cluster = optional(object({
        msk_cluster_arn = string
      }))
      apache_kafka_cluster = optional(object({
        apache_kafka_cluster_id = string
        bootstrap_broker_string = string
      }))
      client_authentication = optional(object({
        mtls = optional(object({
          secret_arn = string
        }))
        sasl_scram = optional(object({
          mechanism  = string
          secret_arn = string
        }))
      }))
      encryption_in_transit = optional(object({
        root_ca_certificate = string
      }))
      vpc_config = optional(object({
        security_groups_ids = optional(set(string))
        subnet_ids          = set(string)
      }))
    }))
    replication_info_list = object({
      consumer_group_replication = list(object({
        consumer_group_offset_sync_mode     = optional(string)
        consumer_groups_to_exclude          = optional(set(string))
        consumer_groups_to_replicate        = set(string)
        detect_and_copy_new_consumer_groups = optional(bool)
        synchronise_consumer_group_offsets  = optional(bool)
      }))
      source_kafka_cluster_arn = optional(string)
      source_kafka_cluster_id  = optional(string)
      target_compression_type  = string
      target_kafka_cluster_arn = optional(string)
      target_kafka_cluster_id  = optional(string)
      topic_replication = list(object({
        copy_access_control_lists_for_topics = optional(bool)
        copy_topic_configurations            = optional(bool)
        detect_and_copy_new_topics           = optional(bool)
        starting_position = optional(object({
          type = optional(string)
        }))
        topic_name_configuration = optional(object({
          type = optional(string)
        }))
        topics_to_exclude   = optional(set(string))
        topics_to_replicate = set(string)
      }))
    })
    log_delivery = optional(object({
      replicator_log_delivery = optional(object({
        cloudwatch_logs = optional(object({
          enabled   = bool
          log_group = optional(string)
        }))
        firehose = optional(object({
          delivery_stream = optional(string)
          enabled         = bool
        }))
        s3 = optional(object({
          bucket  = optional(string)
          enabled = bool
          prefix  = optional(string)
        }))
      }))
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.msk_replicators : (
        length(v.kafka_cluster) >= 2 && length(v.kafka_cluster) <= 2
      )
    ])
    error_message = "Each kafka_cluster list must contain between 2 and 2 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.msk_replicators : (
        length(v.replication_info_list.consumer_group_replication) >= 1
      )
    ])
    error_message = "Each consumer_group_replication list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.msk_replicators : (
        length(v.replication_info_list.topic_replication) >= 1
      )
    ])
    error_message = "Each topic_replication list must contain at least 1 items"
  }
  # Note: 11 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

