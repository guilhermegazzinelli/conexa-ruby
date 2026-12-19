# frozen_string_literal: true

require "json"
require "set"

# Reads docs/api-v2-reference.md, a Markdown extraction of Conexa's published
# API v2 documentation (Postman collection 2s93RZMpcB, extracted 2026-12-19), and
# answers "is this verb + path documented?" and "which fields does a successful
# response carry?".
#
# It replaced docs/postman-collection.json (2026-08-13) as the reference of
# record because the 2026-12 documentation moved the action endpoints from
# `/resource/action/:id` to `/resource/:id/action` and added 12 operations. The
# JSON export stays in the repository as history; nothing reads it any more.
#
# Format this parser relies on, all of it produced by the extraction:
# - every operation is a `### VERB /path` heading;
# - response examples are bullets `- **(name)** — 2xx Status`, followed by an
#   optional "Requisição do exemplo" block and then the response block;
# - JSON blocks may carry `// ...` and `/* ... */` comments, and long arrays are
#   cut to their first item.
module ApiReference
  PATH = File.expand_path("../../docs/api-v2-reference.md", __dir__)

  OPERATION = %r{\A### (GET|POST|PUT|PATCH|DELETE) (/\S*)}
  EXAMPLE   = /\A- \*\*\(.*?— (\d{3})\b/
  REQUEST   = /\ARequisição do exemplo/

  class << self
    # @return [Set<Array(String, String)>] every documented ["GET", "/customers"]
    def operations
      @operations ||= begin
        ops = sections.keys.to_set
        raise "#{PATH} yielded no operations — the extraction format probably changed" if ops.empty?

        ops.freeze
      end
    end

    def documented?(method, path)
      operations.include?([method.to_s.upcase, path])
    end

    # Every field name appearing in any successful response example for an
    # operation, unwrapping the `data` envelope.
    #
    # Deliberately a union across examples, never an exact set: the
    # documentation under-documents responses (the live API returns `isActive`
    # on `GET /contract/:id` long before any export showed it), so "this
    # response has exactly these fields" would report real fields as missing.
    #
    # @return [Array<String>]
    def response_fields(method, path)
      key = [method.to_s.upcase, path]
      @response_fields ||= {}
      @response_fields[key] ||= collect_response_fields(Array(sections[key]))
    end

    # @return [Array<String>] the verbs documented for a path, for error messages
    def methods_for(path)
      operations.select { |(_, p)| p == path }.map(&:first).sort
    end

    private

    # @return [Hash{Array(String, String) => Array<String>}] operation => its lines
    def sections
      @sections ||= begin
        raise "missing #{PATH}" unless File.exist?(PATH)

        result = {}
        current = nil
        File.readlines(PATH, chomp: true).each do |line|
          if (match = OPERATION.match(line))
            current = result[[match[1], match[2]]] = []
          elsif line.start_with?("## ")
            current = nil
          elsif current
            current << line
          end
        end
        result
      end
    end

    def collect_response_fields(lines)
      fields = []
      each_response_block(lines) { |json| fields |= field_names(json) }
      fields
    end

    # Yields the response body of every 2xx example.
    #
    # An example can carry a request block before its response, introduced by
    # a "Requisição do exemplo" line — sometimes "Requisição do exemplo:" alone,
    # sometimes "Requisição do exemplo: id = 32" with the body still following.
    # So the response is the *last* block of the example, unless that block was
    # itself introduced as the request (a 204 that shows only what was sent).
    def each_response_block(lines)
      examples(lines).each do |example|
        next unless example[:status].between?(200, 299)

        last = example[:blocks].last
        next if last.nil? || (last[:request] && example[:blocks].size == 1)

        yield last[:body]
      end
    end

    # @return [Array<Hash>] {status:, blocks: [{body:, request:}]} per example
    def examples(lines)
      result = []
      block = nil
      intro = nil

      lines.each do |line|
        if block
          next block << line unless line.start_with?("```")

          result.last&.fetch(:blocks)&.push(body: block.join("\n"), request: intro)
          block = nil
        elsif line.start_with?("```json")
          block = []
        else
          intro = read_prose(line, result, intro)
        end
      end

      result
    end

    # A prose line either opens a new example or, when it says "Requisição do
    # exemplo" and ends in a colon, announces that the next block is the request.
    # @return [Boolean, nil] the updated "next block is a request" flag
    def read_prose(line, result, intro)
      if (match = EXAMPLE.match(line))
        result << { status: match[1].to_i, blocks: [] }
        nil
      elsif line.strip.empty?
        intro
      else
        line.match?(REQUEST) && line.rstrip.end_with?(":")
      end
    end

    def field_names(text)
      decoded = parse_lenient(text)
      return [] unless decoded.is_a?(Hash)

      # `decoded["data"] || decoded` would fall through to the envelope when
      # `data` is present but null, reporting "data"/"pagination" as fields.
      rows = decoded.key?("data") ? Array(decoded["data"]) : [decoded]
      rows.flat_map { |row| row.is_a?(Hash) ? row.keys : [] }.uniq
    end

    # The examples are hand-annotated JSON: comments and the trailing commas
    # left behind when lines were commented out. Strip both before parsing.
    # Line comments are only recognised at the start of a line or after
    # whitespace, so a "https://" inside a string survives.
    def parse_lenient(text)
      cleaned = text.gsub(%r{/\*.*?\*/}m, "")
                    .gsub(%r{(^|\s)//.*$}, '\1')
                    .gsub(/,(\s*[}\]])/, '\1')
      JSON.parse(cleaned)
    rescue JSON::ParserError
      nil
    end
  end
end
