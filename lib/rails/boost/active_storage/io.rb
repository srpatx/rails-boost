require "active_storage"

module Rails::Boost
  module ActiveStorage
    class ActiveStorageIO
      include Enumerable

      def initialize(blob)
        @blob = blob
        @pos = 0
        @eof = false
      end

      def unbuffered_read(length)
        return nil if @eof

        range = @pos...(@pos + length)

        @blob.service.download_chunk(@blob.key, range).tap do |content|
          @eof = true if content.length < length
          @pos += content.length
        end
      end

      def unbuffered_seek(offset, whence)
        @eof = false
        @pos = (
          case whence
          when ::IO::SEEK_SET then offset
          when ::IO::SEEK_CUR then @pos + offset
          else raise ArgumentError
          end
        )
      end

      # rubocop:disable Metrics/MethodLength
      def read(length = nil)
        if length.nil?
          # Read all remaining content
          result = ""
          until eof?
            chunk = read(1024)
            break if chunk.nil?

            result << chunk
          end
          result
        elsif length.negative?
          raise ArgumentError.new("negative length #{length} given")
        elsif length.zero?
          ""
        else
          unbuffered_read(length)
        end
      end
      # rubocop:enable Metrics/MethodLength

      def eof?
        @eof
      end

      attr_reader :pos

      def pos=(new_pos)
        @eof = false
        @pos = new_pos
      end

      def rewind
        @pos = 0
        @eof = false
      end

      def each
        return enum_for(:each) unless block

        while (chunk = read(1024))
          yield(chunk)
        end
      end
    end
  end
end
