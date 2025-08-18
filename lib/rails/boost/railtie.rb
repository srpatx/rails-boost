module Rails::Boost
  class Railtie < Rails::Railtie
    # Configure Rails 7 compatible settings
    initializer "rails-boost.configuration", before: "action_controller" do
      # Only set this option if it exists (Rails 7.2+)
      if config.respond_to?(:allow_forgery_protection_origin_check=)
        config.allow_forgery_protection_origin_check = false
      end
      
      puts "respond_to? csrf_token_format=: #{Rails.application.config.action_controller.respond_to?(:csrf_token_format=)}"
      if Rails.application.config.action_controller.respond_to?(:csrf_token_format=)
        Rails.application.config.action_controller.csrf_token_format = :url_safe
      end
    end

    initializer "rails-boost.action_controller.parameters.acceptable", after: "action_controller" do
      require "rails/boost/action_controller/parameters/acceptable"
      ::ActionController::Parameters.instance_eval do
        include Rails::Boost::ActionController::Parameters::Acceptable
      end
    end

    initializer "rails-boost.action_controller.parameters.hash_polymorphism", after: "action_controller" do
      require "rails/boost/action_controller/parameters/hash_polymorphism"
      ::ActionController::Parameters.instance_eval do
        include Rails::Boost::ActionController::Parameters::HashPolymorphism
      end
    end

    initializer "rails-boost.action_controller.params_wrapper", after: "action_controller" do
      require "rails/boost/action_controller/params_wrapper"
      ::ActionController::ParamsWrapper.instance_eval do
        include Rails::Boost::ActionController::ParamsWrapper
      end
    end

    initializer "rails-boost.action_controller.transform_request_keys", after: "action_controller" do
      require "rails/boost/action_controller/transform_request_keys"
      ::ActionController::Base.instance_eval do
        prepend Rails::Boost::ActionController::TransformRequestKeys
      end
    end

    initializer "rails-boost.active_record.named_parameters", after: "active_record" do
      require "rails/boost/active_record/named_parameters"
      ::ActiveRecord::Base.instance_eval do
        prepend Rails::Boost::ActiveRecord::NamedParameters
      end
    end

    initializer "rails-boost.active_record.active_storage_keys", after: "active_record" do
      require "rails/boost/active_record/active_storage_keys"
      ::ActiveRecord::Base.singleton_class.instance_eval do
        prepend Rails::Boost::ActiveRecord::ActiveStorageKeys
      end
    end

    initializer "rails-boost.active_record.types.set", after: "active_record" do
      require "rails/boost/active_record/type/set"
      ::ActiveRecord::Type.register(:set, Rails::Boost::ActiveRecord::Type::Set)
    end

    initializer "rails-boost.active_storage.blob.sensible_key" do
      require "rails/boost/active_storage/blob/sensible_key"

      ActiveSupport.on_load(:active_storage_blob) do
        ::ActiveStorage::Blob.instance_eval do
          prepend Rails::Boost::ActiveStorage::Blob::SensibleKey
        end
      end
    end

    initializer "rails-boost.active_support.hash_with_indifferent_access.opinionated_keys", after: "active_support" do
      require "rails/boost/active_support/hash_with_indifferent_access/opinionated_keys"
      ::ActiveSupport::HashWithIndifferentAccess.instance_eval do
        prepend Rails::Boost::ActiveSupport::HashWithIndifferentAccess::OpinionatedKeys
      end
    end

    initializer "rails-boost.active_job.optional_callbacks", after: "active_job" do
      require "rails/boost/active_job/optional_callbacks"
      ::ActiveJob::Base.instance_eval do
        prepend Rails::Boost::ActiveJob::OptionalCallbacks
      end
    end

    initializer "rails-boost.action_dispatch.routing.canonical_host", after: "action_dispatch" do
      require "rails/boost/action_dispatch/routing/canonical_host"
      ::ActionDispatch::Routing::Mapper.instance_eval do
        include Rails::Boost::ActionDispatch::Routing::CanonicalHost
      end
    end

    rake_tasks do
      load "rails/boost/tasks/db.rake"
    end
  end
end

