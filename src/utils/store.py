from dataclasses import dataclass
from datetime import datetime
from typing import Any, TypeVar, Generic, Tuple, Union

StorageItem = TypeVar("StorageItem")
StorageTuple = Tuple[str, StorageItem]


@dataclass
class StorageEntry(Generic[StorageItem]):
    ts: datetime
    name: str
    data: StorageItem


class Store(Generic[StorageItem]):
    latest: StorageTuple

    def __init__(self) -> None:
        self.items: list[StorageEntry] = []

    def index(self, index: int) -> StorageEntry:
        return self.items[index]

    def name(self, name: str, filter: bool = False):
        if filter:
            return self._filter_by_name(name)
        else:
            return self._get_by_name(name)

    def _filter_by_name(self, name: str) -> list[StorageEntry]:
        return [item for item in self.items if name in item.name]

    def _get_by_name(self, name: str) -> StorageEntry:
        filtered = self._filter_by_name(name)
        if len(filtered) == 0:
            raise ValueError(f"Name '{name}' doesn't exist")
        if len(filtered) > 1:
            raise ValueError(f"Multiple entries with name '{name}'")
        return filtered[0]

    def clear_all(self):
        self.items = []

    def names(self) -> list[str]:
        return [i.name for i in self.items]

    def __setattr__(self, name: str, value: Any) -> Union[Any, None]:
        if name == "latest":
            if (
                not isinstance(value, tuple)
                or len(value) != 2
                or not isinstance(value[0], str)
            ):
                raise TypeError("latest must be a tuple of (str, StorageItem)")
            existing = self._filter_by_name(value[0])
            if len(existing) > 0:
                raise ValueError(f"{value[0]} is already in store")
            new_entry = StorageEntry(
                ts=datetime.now(),
                name=value[0],
                data=value[1],
            )
            self.items.append(new_entry)
            super().__setattr__(name, value[1])
            return new_entry
        else:
            super().__setattr__(name, value)
