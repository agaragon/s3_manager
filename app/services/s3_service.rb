require 'aws-sdk-s3'

class S3Service
  def initialize(access_key_id, secret_access_key, region = 'us-east-1')
    @access_key_id = access_key_id
    @secret_access_key = secret_access_key
    @region = region
    @client = nil
  end

  def client
    @client ||= Aws::S3::Client.new(
      access_key_id: @access_key_id,
      secret_access_key: @secret_access_key,
      region: @region
    )
  end

  def validate_credentials
    client.list_buckets
    true
  rescue Aws::Errors::ServiceError => e
    raise "Invalid credentials: #{e.message}"
  end

  def list_buckets
    response = client.list_buckets
    response.buckets.map do |bucket|
      {
        name: bucket.name,
        creation_date: bucket.creation_date
      }
    end
  rescue Aws::Errors::ServiceError => e
    raise "Error listing buckets: #{e.message}"
  end

  def list_objects(bucket_name, prefix = '', delimiter = '/')
    prefix = prefix.chomp('/') unless prefix.empty?
    
    response = client.list_objects_v2(
      bucket: bucket_name,
      prefix: prefix,
      delimiter: delimiter
    )

    folders = []
    files = []

    # Common prefixes represent "folders"
    if response.common_prefixes
      response.common_prefixes.each do |common_prefix|
        folder_name = common_prefix.prefix.sub(prefix + '/', '').chomp('/') unless prefix.empty?
        folder_name = common_prefix.prefix.chomp('/') if prefix.empty?
        
        folders << {
          name: folder_name || common_prefix.prefix.chomp('/'),
          prefix: common_prefix.prefix,
          type: 'folder'
        }
      end
    end

    # Contents represent files
    if response.contents
      response.contents.each do |object|
        # Skip the prefix itself if it matches exactly (it's a folder marker)
        next if object.key == prefix && prefix != ''
        
        file_name = object.key.sub(prefix + '/', '') unless prefix.empty?
        file_name = object.key if prefix.empty?
        
        files << {
          name: file_name,
          key: object.key,
          size: object.size,
          last_modified: object.last_modified,
          etag: object.etag,
          type: 'file'
        }
      end
    end

    {
      folders: folders,
      files: files,
      prefix: prefix
    }
  rescue Aws::Errors::ServiceError => e
    raise "Error listing objects: #{e.message}"
  end

  def upload_file(bucket_name, key, file_path, content_type = nil)
    file_body = File.read(file_path)
    
    options = {
      bucket: bucket_name,
      key: key,
      body: file_body
    }
    
    options[:content_type] = content_type if content_type
    
    client.put_object(options)
  rescue Aws::Errors::ServiceError => e
    raise "Error uploading file: #{e.message}"
  end

  def download_file(bucket_name, key)
    response = client.get_object(bucket: bucket_name, key: key)
    response.body.read
  rescue Aws::Errors::ServiceError => e
    raise "Error downloading file: #{e.message}"
  end

  def get_object_metadata(bucket_name, key)
    response = client.head_object(bucket: bucket_name, key: key)
    {
      content_type: response.content_type,
      content_length: response.content_length,
      last_modified: response.last_modified,
      etag: response.etag
    }
  rescue Aws::Errors::ServiceError => e
    raise "Error getting object metadata: #{e.message}"
  end

  def delete_object(bucket_name, key)
    client.delete_object(bucket: bucket_name, key: key)
  rescue Aws::Errors::ServiceError => e
    raise "Error deleting file: #{e.message}"
  end
end

