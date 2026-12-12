# frozen_string_literal: true

module OutfitSite
  class Git
    def initialize(folder) = @folder = folder

    def run(*arguments, input: "", env: {}, timeout: nil)
      Open3.popen3(env, "git", "-C", @folder, *arguments, pgroup: true) do |stdin, stdout, stderr, process|
        output = Thread.new { stdout.read }
        error = Thread.new { stderr.read }
        stdin.write(input)
        stdin.close
        finished = process.join(timeout)
        stop(process) unless finished
        [output, error].each(&:join)
        raise Error, "git #{arguments.first} took more than #{timeout} seconds in #{@folder}" unless finished
        raise Error, "git #{arguments.first} failed in #{@folder}: #{error.value.strip}" unless process.value.success?

        output.value
      end
    end

    # A fetch can wait on the network forever. Killing the whole process
    # group ends the helper that git starts for HTTPS too, which holds the
    # pipes open.
    private def stop(process)
      Process.kill(:KILL, -process.pid)
      process.join
    end
  end
end
