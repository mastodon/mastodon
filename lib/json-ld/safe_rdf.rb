# frozen_string_literal: true

# This is a monkey-patch for the `json-ld` gem to add a `safe` mode parameter to `toRdf`.
# “Safe” mode in itself is not specified, but we aim to raise an error in dangerous cases.
#
# See https://github.com/ruby-rdf/json-ld/issues/63

module JSON
  module LD
    class API
      def self.toRdf(input, expanded: false, **options) # rubocop:disable Naming/MethodName
        unless block_given?
          results = []
          results.extend(RDF::Enumerable)
          toRdf(input, expanded: expanded, **options) do |stmt|
            results << stmt
          end
          return results
        end

        options = {
          extractAllScripts: true,
        }.merge(options)

        # Flatten input to simplify processing
        flattened_input = API.flatten(input, nil, expanded: expanded, ordered: false, **options)

        API.new(flattened_input, nil, **options) do
          # 1) Perform the Expansion Algorithm on the JSON-LD input.
          #    This removes any existing context to allow the given context to be cleanly applied.
          # log_debug(".toRdf") {"flattened input: #{flattened_input.to_json(JSON_STATE) rescue 'malformed json'}"}

          # Recurse through input
          flattened_input.each do |node|
            item_to_rdf(node) do |statement|
              if statement.predicate.node?
                raise JsonLdError, "blank node: #{statement}" if options[:safe]
                next unless options[:produceGeneralizedRdf]
              end

              # Drop invalid statements (other than IRIs)
              unless statement.valid_extended?
                raise JsonLdError, "invalid statement: #{statement}" if options[:safe]

                # log_debug(".toRdf") {"drop invalid statement: #{statement.to_nquads}"}
                next
              end

              yield statement
            end
          end
        end
      end
    end
  end
end
