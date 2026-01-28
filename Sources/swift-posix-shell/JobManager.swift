import Foundation

struct Job {
    let id: Int
    let command: String
    let processes: [Process]
    let startTime: Date

    var isRunning: Bool {
        processes.contains(where: { $0.isRunning })
    }
}

final class JobManager {
    private var jobs: [Job] = []
    private var nextId: Int = 1
    private let formatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .none
        df.timeStyle = .medium
        return df
    }()

    func register(command: String, processes: [Process]) -> Job {
        let job = Job(id: nextId, command: command, processes: processes, startTime: Date())
        jobs.append(job)
        nextId += 1
        return job
    }

    func pruneCompleted() -> [Job] {
        var finished: [Job] = []
        var active: [Job] = []
        for job in jobs {
            if job.isRunning {
                active.append(job)
            } else {
                finished.append(job)
            }
        }
        jobs = active
        return finished
    }

    func describeActiveJobs() -> [String] {
        jobs.map { job in
            let status = job.isRunning ? "running" : "done"
            let started = formatter.string(from: job.startTime)
            return "[\(job.id)] \(status) \(job.command) (started \(started))"
        }
    }
}
