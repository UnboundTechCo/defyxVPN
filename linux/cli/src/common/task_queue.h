#pragma once

#include <condition_variable>
#include <deque>
#include <functional>
#include <future>
#include <mutex>
#include <thread>

namespace defyx_cli {

// Runs tasks one after another on a thread of its own, so what they change is
// never changed by two at once.
class TaskQueue {
 public:
  TaskQueue();
  // Runs the tasks still queued, then ends the thread.
  ~TaskQueue();

  TaskQueue(const TaskQueue&) = delete;
  TaskQueue& operator=(const TaskQueue&) = delete;

  void Post(std::function<void()> task);

  // Runs task on the queue's thread and waits for its result. Never call it
  // from a task of the same queue: it would wait for itself.
  template <typename T>
  T Call(std::function<T()> task) {
    auto promise = std::make_shared<std::promise<T>>();
    std::future<T> result = promise->get_future();
    Post([promise, task]() {
      try {
        promise->set_value(task());
      } catch (...) {
        promise->set_exception(std::current_exception());
      }
    });
    return result.get();
  }

  // Waits until every task posted so far has run.
  void Drain();

 private:
  void Run();

  std::mutex mutex_;
  std::condition_variable wake_;
  std::deque<std::function<void()>> tasks_;
  bool stopping_ = false;
  std::thread thread_;
};

}  // namespace defyx_cli
